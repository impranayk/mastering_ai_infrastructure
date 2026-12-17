# Lab 5 · Serve and autoscale on Kubernetes
# The commands from the book, in the book's order. Run them one step at a time as the book
# explains, checking each result; this is not a script to run in one go.

# --- Deploy
read -rsp "Hugging Face token: " HF_TOKEN; echo     # on its own line; see Secrets in the labs, Lab 0
printf %s "$HF_TOKEN" | kubectl create secret generic hf --from-file=token=/dev/stdin
kubectl apply -f vllm-deploy.yaml
kubectl get pods -w                       # Ctrl+C once the pod shows 1/1 Running
kubectl port-forward svc/vllm 8000:8000 &      # then reuse the curl calls from Lab 2

# --- Free the GPU and port 8000
kill %1 2>/dev/null; pkill -f "port-forward svc/vllm"   # stop the 5.1 port-forward
kubectl scale deploy/vllm --replicas=0                  # free the GPU for KServe

# --- cert-manager and KServe 0.21 in Standard mode
helm repo add jetstack https://charts.jetstack.io --force-update
helm install cert-manager jetstack/cert-manager -n cert-manager --create-namespace \
  --version v1.21.0 --set crds.enabled=true --wait
helm upgrade -i kserve-crd oci://ghcr.io/kserve/charts/kserve-crd \
  -n kserve --create-namespace --version v0.21.0 --wait
helm upgrade -i kserve-resources oci://ghcr.io/kserve/charts/kserve-resources \
  -n kserve --version v0.21.0 --wait \
  --set kserve.version=v0.21.0 --set kserve.controller.deploymentMode=Standard
helm upgrade -i kserve-runtime-configs oci://ghcr.io/kserve/charts/kserve-runtime-configs \
  -n kserve --version v0.21.0 --wait \
  --set kserve.version=v0.21.0 --set kserve.servingruntime.enabled=true

# --- Give the model downloader enough memory
# KServe downloads the model in an init container limited to 1 GiB by default: too small for 15 GB.
# In 0.21 the limit comes from this cluster-wide resource (the ConfigMap setting has no effect):
kubectl patch clusterstoragecontainer default --type merge \
  -p '{"spec":{"container":{"resources":{"limits":{"memory":"16Gi"},"requests":{"memory":"2Gi"}}}}}'

# --- Deploy through KServe and reach it without an ingress
kubectl apply -f inference-service.yaml
kubectl get inferenceservice qwen -w
kubectl get pods,svc -l serving.kserve.io/inferenceservice=qwen
kubectl port-forward svc/qwen-predictor 8000:80 &      # check the service name and port listed above

# --- What success looks like. My own run stopped before this point (Lessons, case 5).
# NAME   URL                               READY   AGE
# qwen                                     False   20s
# qwen   http://qwen-default.example.com   True    6m40s

# NAME                              READY   STATUS    RESTARTS   AGE
# pod/qwen-predictor-5f8b9c7d6-wq4rt   1/1     Running   0          6m40s

# --- Back to the plain Deployment, then KEDA and the ServiceMonitor
pkill -f "port-forward svc/qwen-predictor"
kubectl delete inferenceservice qwen
kubectl scale deploy/vllm --replicas=1
kubectl rollout status deploy/vllm --timeout 15m   # wait until it is ready
helm repo add kedacore https://kedacore.github.io/charts --force-update
helm install keda kedacore/keda -n keda --create-namespace --version 2.21.0 --wait
kubectl apply -f vllm-servicemonitor.yaml

# --- Apply and check the scaler
kubectl apply -f scaledobject.yaml
kubectl get scaledobject vllm
kubectl get hpa

# --- Heavy load, and what it does to the pods
BENCH_EXEC="kubectl exec deploy/vllm --" BENCH_URL=http://vllm:8000 bench 300 1500    # through the Service
kubectl get pods -w                                           # in a second terminal

# --- Stop background jobs
jobs                                        # port-forwards still running from this lab
kill %1 %2 2>/dev/null; pkill -f "kubectl port-forward"
