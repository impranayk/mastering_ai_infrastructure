# Lab 12 · Partition a GPU with MIG
# The commands from the book, in the book's order. Run them one step at a time as the book
# explains, checking each result; this is not a script to run in one go.

# --- Create and inspect MIG instances (profile names shown are for an 80 GB A100/H100)
sudo nvidia-smi -i 0 -mig 1          # enable MIG mode (may need a GPU reset or reboot)
nvidia-smi -i 0 --query-gpu=mig.mode.current --format=csv
sudo nvidia-smi mig -lgip            # list GPU instance profiles and how many fit
# create three 1g slices and one 3g slice (profile IDs come from the -lgip output)
sudo nvidia-smi mig -cgi 1g.10gb,1g.10gb,1g.10gb,3g.40gb -C
nvidia-smi -L                        # each MIG device has its own UUID
sudo nvidia-smi mig -dci && sudo nvidia-smi mig -dgi   # destroy the slices
sudo nvidia-smi -i 0 -mig 0          # MIG off (may need a GPU reset or reboot)

# --- The isolation test as commands
sudo nvidia-smi -i 0 -mig 1                  # skip these two lines if the 12.1 slices still exist
sudo nvidia-smi mig -cgi 1g.10gb,3g.40gb -C   # then nvidia-smi -L: each UUID starts with MIG-
# 1-2: workload a on a 1g slice, neighbour b on the 3g slice (UUIDs from nvidia-smi -L)
docker run -d --name a --gpus '"device=<1g-uuid>"' --ipc=host -p 127.0.0.1:8000:8000 \
  -v ~/.cache/huggingface:/root/.cache/huggingface vllm/vllm-openai:v0.30.0 \
  --model Qwen/Qwen2.5-1.5B-Instruct --served-model-name chat --max-model-len 4096
docker run -d --name b --gpus '"device=<3g-uuid>"' --ipc=host -p 127.0.0.1:8001:8000 \
  -v ~/.cache/huggingface:/root/.cache/huggingface vllm/vllm-openai:v0.30.0 \
  --model Qwen/Qwen2.5-1.5B-Instruct --served-model-name chat --max-model-len 4096
docker logs -f a       # wait for 'Application startup complete', Ctrl+C; repeat for b
# 3: a alone, then again while b is busy (start b's load in a second terminal)
. ~/mastering/bench.sh      # load bench (Section 22.8) in both terminals
BENCH_MODEL=Qwen/Qwen2.5-1.5B-Instruct BENCH_EXEC="docker exec a" bench 8 160 1000 200
BENCH_MODEL=Qwen/Qwen2.5-1.5B-Instruct BENCH_EXEC="docker exec b" bench 64 6400 1000 200
# 4: without MIG. Stop both first: MIG cannot be turned off while a slice is in use
docker rm -f a b
sudo nvidia-smi mig -dci && sudo nvidia-smi mig -dgi && sudo nvidia-smi -i 0 -mig 0
docker run -d --name a --gpus all --ipc=host -p 127.0.0.1:8000:8000 \
  -v ~/.cache/huggingface:/root/.cache/huggingface vllm/vllm-openai:v0.30.0 \
  --model Qwen/Qwen2.5-1.5B-Instruct --served-model-name chat --max-model-len 4096 --gpu-memory-utilization 0.4
docker run -d --name b --gpus all --ipc=host -p 127.0.0.1:8001:8000 \
  -v ~/.cache/huggingface:/root/.cache/huggingface vllm/vllm-openai:v0.30.0 \
  --model Qwen/Qwen2.5-1.5B-Instruct --served-model-name chat --max-model-len 4096 --gpu-memory-utilization 0.4
# wait for both servers again, repeat step 3, and finish with: docker rm -f a b

# --- Let the GPU Operator's MIG manager configure the GPU
helm repo add nvidia https://helm.ngc.nvidia.com/nvidia && helm repo update
helm install gpu-operator nvidia/gpu-operator -n gpu-operator --create-namespace \
  --version v26.7.1 --wait --set driver.enabled=false --set toolkit.enabled=false \
  --set dcgmExporter.serviceMonitor.enabled=false --set mig.strategy=single
# for mixed instead: helm upgrade gpu-operator nvidia/gpu-operator -n gpu-operator \
#   --version v26.7.1 --reuse-values --set mig.strategy=mixed
kubectl label node <node> nvidia.com/mig.config=all-1g.10gb --overwrite
kubectl get node <node> -L nvidia.com/mig.config.state -w   # pending -> rebooting -> success
kubectl get node <node> -o json | jq '.status.allocatable'   # several nvidia.com/gpu (single strategy)
# a pod then requests one slice:  resources: {limits: {nvidia.com/gpu: 1}}
# with mig.strategy=mixed the resource is named nvidia.com/mig-1g.10gb instead
kubectl label node <node> nvidia.com/mig.config=all-disabled --overwrite   # MIG off; allocatable may read 0 briefly
