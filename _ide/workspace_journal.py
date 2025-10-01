# 2025-09-30T12:33:09.851098400
import vitis

client = vitis.create_client()
client.set_workspace(path="SMC")

comp = client.create_hls_component(name = "hls_component",cfg_file = ["C:\Users\suoud\SMC\design_1_wrapper.xsa"],template = "empty_hls_component")

comp = client.create_hls_component(name = "hls_component_application",cfg_file = ["hls_config.cfg"],template = "empty_hls_component")

client.delete_component(name="hls_component_application")

vitis.dispose()

