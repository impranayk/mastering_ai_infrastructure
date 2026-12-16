# The benchmark command from Section 22.8. Load it with:  . bench.sh
# then, for example:  BENCH_EXEC="docker exec vllm" bench 16 160

bench() {   # bench <users> <requests> [input tokens] [output tokens]
  $BENCH_EXEC vllm bench serve --backend openai-chat --endpoint /v1/chat/completions \
    --base-url "${BENCH_URL:-http://localhost:8000}" --model chat \
    --tokenizer "${BENCH_MODEL:-Qwen/Qwen2.5-7B-Instruct}" \
    --dataset-name random --random-input-len "${3:-2000}" \
    --random-output-len "${4:-300}" \
    --num-prompts "$2" --max-concurrency "$1" --temperature 0 --seed $RANDOM \
    --percentile-metrics ttft,tpot,itl,e2el --metric-percentiles 50,95,99
}
