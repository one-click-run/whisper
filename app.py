import whisper
import gradio as gr
import torch
import os
from pathlib import Path

# 检查硬件加速
def 获取运行设备():
    if torch.cuda.is_available():
        return "cuda"
    elif torch.backends.mps.is_available():
        return "mps"
    return "cpu"

设备 = 获取运行设备()
print(f"正在使用设备: {设备}")

# 模型缓存
模型字典 = {}

def 语音转文字(音频文件路径, 模型名称, 语言, 初始提示词):
    if 音频文件路径 is None:
        return "请上传音频文件"
    
    # 加载模型 (单例模式)
    if 模型名称 not in 模型字典:
        print(f"正在加载模型: {模型名称}...")
        模型字典[模型名称] = whisper.load_model(模型名称, device=设备)
    
    模型 = 模型字典[模型名称]
    
    print(f"正在转录: {音频文件路径}")
    转录结果 = 模型.transcribe(
        音频文件路径, 
        language=语言 if 语言 != "自动识别" else None,
        initial_prompt=初始提示词,
        verbose=True
    )
    
    return 转录结果["text"]

# 创建界面
界面 = gr.Interface(
    fn=语音转文字,
    inputs=[
        gr.Audio(type="filepath", label="上传音频文件"),
        gr.Dropdown(
            choices=["tiny", "base", "small", "medium", "large-v3"], 
            value="small", 
            label="选择模型 (small 性价比最高)"
        ),
        gr.Dropdown(
            choices=["自动识别", "zh", "en", "ja", "ko"], 
            value="zh", 
            label="语言"
        ),
        gr.Textbox(label="初始提示词 (可选, 用于提升准确率)", placeholder="例如: 这是一段关于人工智能的讨论")
    ],
    outputs=gr.Textbox(label="转录结果"),
    title="Whisper 语音转文字工具",
    description="基于 OpenAI Whisper 的本地化语音识别工具。完全免费, 保护隐私。",
    theme="soft"
)

if __name__ == "__main__":
    # 启动界面
    界面.launch(server_name="127.0.0.1", server_port=7860)
