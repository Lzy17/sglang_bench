MODEL_PATH=$1

export LD_LIBRARY_PATH=/opt/rocm/lib:/usr/local/lib
#export LD_LIBRARY_PATH=${RCCL_HOME_DIR}/build/release:${ANP_HOME_DIR}/build:${RCCL_HOME_DIR}/build/release/_deps/fmt-build:${LD_LIBRARY_PATH}

#export GLOG_v=3
#export NCCL_DEBUG=INFO
#export NCCL_DEBUG_SUBSYS=ALL

timestamp=$(date +"%Y%m%d_%H%M%S")

# Use this ip in your proxy launch
host_ip="$(ip -o -4 addr show eno0 | awk '{print $4}' | cut -d/ -f1)"
echo "Using ip: ${host_ip}"

# Your --disaggregation-ib-device should be the rdma you want to use
IB_DEVS="$(ibv_devinfo 2>/dev/null | awk '/hca_id:/{print $2}' | paste -sd, -)"
echo "Using --disaggregation-ib-device: ${IB_DEVS}"

python3 -m sglang.launch_server \
--model-path $MODEL_PATH \
--disaggregation-mode prefill \
--disaggregation-ib-device ${IB_DEVS} \
--host=${host_ip} \
--port 30025 \
--tensor-parallel-size 8 \
--trust-remote-code \
--chunked-prefill-size 196608 \
--mem-fraction-static 0.8 --disable-radix-cache \
--num-continuous-decode-steps 4 \
--max-prefill-tokens 196608 \
--cuda-graph-max-bs 128 \
--kv-cache-dtype fp8_e4m3 \
--max-running-requests 128 \
> ./sglang_server_prefill_node-${timestamp}.log 2>&1
