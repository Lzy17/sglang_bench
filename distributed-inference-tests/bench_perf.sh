#!/bin/bash
set -euo pipefail
set -x

timestamp=$(date +"%Y%m%d_%H%M%S")
logfile="bench_output_${timestamp}.txt"

exec > >(tee "$logfile") 2>&1

echo "Running warm-up..."

warmup_input_size=8000
warmup_output_size=1000
warmup_request_rate=4
warmup_concurrency=4
warmup_num_prompts=32

python3 -m sglang.bench_serving \
  --model /huggingface/hub/models--deepseek-ai--DeepSeek-R1/snapshots/56d4cbbb4d29f4355bab4b9a39ccb717a14ad5ad/ \
  --dataset-name random \
  --host 0.0.0.0 \
  --port 30028 \
  --num-prompts "${warmup_num_prompts}" \
  --random-input-len "${warmup_input_size}" \
  --random-output-len "${warmup_output_size}" \
  --random-range-ratio 1 \
  --request-rate "${warmup_request_rate}" \
  --max-concurrency "${warmup_concurrency}" \
  --extra-request-body '{"chat_template_kwargs":{"enable_thinking":false}}'

echo "Warm-up finished. Starting benchmarks..."

input_sizes=(8000)
output_sizes=(1000)
request_rates=(80 96 112 128)
concurrencies=(80)
duration=16

for input_size in "${input_sizes[@]}"; do
  for output_size in "${output_sizes[@]}"; do
    for conc in "${concurrencies[@]}"; do
      for request_rate in "${request_rates[@]}"; do

	if [[ "$request_rate" == "INF" ]]; then
	  num_prompt=128
	else
	  num_prompt=$((request_rate * duration))
	fi

        echo "num_prompt=${num_prompt}, input_size=${input_size}, output_size=${output_size}, request_rate=${request_rate}, max_concurrency=${conc}"

        python3 -m sglang.bench_serving \
          --model /huggingface/hub/models--deepseek-ai--DeepSeek-R1/snapshots/56d4cbbb4d29f4355bab4b9a39ccb717a14ad5ad/ \
          --dataset-name random \
          --host 0.0.0.0 \
          --port 30028 \
          --num-prompts "${num_prompt}" \
          --random-input-len "${input_size}" \
          --random-output-len "${output_size}" \
          --random-range-ratio 1 \
          --request-rate "${request_rate}" \
          --max-concurrency "${conc}" \
          --extra-request-body '{"chat_template_kwargs":{"enable_thinking":false}}'
      done
    done
  done
done

