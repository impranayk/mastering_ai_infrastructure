# Lab 11 · Failure drills
# The commands from the book, in the book's order. Run them one step at a time as the book
# explains, checking each result; this is not a script to run in one go.

# --- Set up for the drills
docker compose stop chat embed     # in the Lab 8 folder, if nvidia-smi still lists them
kubectl apply -f vllm-deploy.yaml  # back to 0.90 memory (Lab 7 applied a copy at 0.45)
# remove the pause from Lab 7: keep the - at the end of the next line
kubectl annotate scaledobject vllm autoscaling.keda.sh/paused-replicas-
kubectl rollout status deploy/vllm --timeout 15m   # wait until it is ready
while true; do kubectl port-forward svc/vllm 8001:8000; sleep 1; done &
PF=$!                              # restarts when a drill replaces the pod

# --- Causing drills 1 to 5 (drill 6 is set in LiteLLM)
# Run ONE drill at a time: copy only that drill's lines, watch what happens, then go on.
# drill 1: cold start. Note the time, then watch kubectl get pods -w until 1/1
date +%T; kubectl delete pod -l app=vllm
# only after the pod is 1/1 again and you have noted the warm time: the cold test
sudo rm -rf /data/hf-cache/* && date +%T && kubectl delete pod -l app=vllm

# drill 2: memory pressure, from a copy so vllm-deploy.yaml stays good
sed -e 's/"16384"/"32768"/' -e 's/"0.90"/"0.32"/' vllm-deploy.yaml > drill2.yaml
kubectl apply -f drill2.yaml
kubectl get pods -l app=vllm -w                  # watch it crash-loop, then Ctrl+C
kubectl logs deploy/vllm --previous | grep -i error
kubectl apply -f vllm-deploy.yaml                # then restore, before drill 3
kubectl rollout status deploy/vllm --timeout 15m   # wait until it is ready

# drill 3: overload at 4 x goodput (32 users if your goodput concurrency was 8)
BENCH_EXEC="kubectl exec deploy/vllm --" bench 32 640

# drill 4: requests from outside the pod, through the port-forward, then kill the server
{ for i in $(seq 100); do
    curl -s -o /dev/null -w "%{http_code}\n" localhost:8001/v1/chat/completions \
      -H "Content-Type: application/json" \
      -d '{"model":"chat","messages":[{"role":"user","content":"Explain GPUs."}],"max_tokens":400}' &
    sleep 0.2
  done; wait; } > drill4.txt &
CLIENT=$!
sleep 5; sudo pkill -9 -f "[v]llm serve"         # from the host, while requests run
wait $CLIENT; sort drill4.txt | uniq -c         # 200 answered; 000 or 5xx failed in flight

# drill 5: a bad release, then roll back
kubectl patch deploy vllm --type json -p \
  '[{"op":"replace","path":"/spec/template/spec/containers/0/args/1","value":"Qwen/no-such-model"}]'
kubectl rollout status deploy/vllm --timeout 180s   # the new pod fails; the old one is gone: an outage
kubectl rollout undo deploy/vllm && kubectl apply -f vllm-deploy.yaml   # then roll back

# --- Watching failures
# useful while the drills run
kubectl get pods -w
kubectl describe pod -l app=vllm | tail -30
kubectl logs -l app=vllm --tail=50 -f
kubectl rollout history deploy/vllm
kubectl rollout undo deploy/vllm
kubectl get events --sort-by=.lastTimestamp | tail -20

# --- Stop the loop
kill $PF; pkill -f "port-forward svc/vllm"     # stop the port-forward loop
rm -f drill2.yaml drill4.txt
