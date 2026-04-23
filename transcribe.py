import whisper
import sys
import os
import torch

def 执行转录(输入路径, 模型名称="small", 语言="zh"):
    # 检查文件是否存在
    if not os.path.exists(输入路径):
        print(f"错误: 找不到文件 {输入路径}")
        return

    # 设备检测
    设备 = "cuda" if torch.cuda.is_available() else "cpu"
    print(f"正在加载模型 '{模型名称}' (设备: {设备})...")

    模型 = whisper.load_model(模型名称, device=设备)

    print(f"正在处理: {输入路径}")
    结果 = 模型.transcribe(输入路径, language=语言)

    # 打印结果
    print("\n--- 转录结果 ---")
    print(结果["text"])
    print("----------------\n")

    # 保存结果到同名 txt 文件
    输出路径 = os.path.splitext(输入路径)[0] + ".txt"
    with open(输出路径, "w", encoding="utf-8") as 文件:
        文件.write(结果["text"])

    print(f"结果已保存至: {输出路径}")

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("用法: python transcribe.py <音频文件路径>")
    else:
        音频路径 = sys.argv[1]
        执行转录(音频路径)
