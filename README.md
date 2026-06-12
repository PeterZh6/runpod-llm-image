# runpod-llm-image — 自建 RunPod 镜像(GHCR)

给"临时 pod 跑 LLM 聊天"用的镜像。基于 Open WebUI 官方 `:ollama` 组合镜像,只加一层
HF CLI,**开机即用,不再每次现装 open-webui / 重装 ollama**。模型仍由运行时脚本
`setup_llm.sh` 拉取(见上层目录的 `README_llm.md`)。

镜像地址(构建后):`ghcr.io/peterzh6/ollama-webui:latest`(GHCR 路径强制小写)

---

## 一、首次设置:推到 GitHub,让云端构建

```bash
# 在本文件夹里
git init -b main
git add .
git commit -m "runpod ollama+webui image"
git remote add origin git@github.com:<你的用户名>/runpod-llm-image.git   # 先在 GitHub 建好空仓库
git push -u origin main
```

push 后,GitHub Actions 会自动构建并推到 GHCR(在仓库的 **Actions** 标签页看进度,约几分钟)。
本机不构建、不上传镜像,只上传这几个文本文件。

## 二、把镜像设为 Public(只需一次)

构建成功后,镜像默认是 private,RunPod 拉不到。去:

**GitHub 头像 → Packages → `ollama-webui` → Package settings → Change visibility → Public**

(设 public 没风险:镜像里没有任何密钥,HF token 是 RunPod 运行时才传进去的。)

## 三、在 RunPod 建模板

- **Container Image**:`ghcr.io/peterzh6/ollama-webui:latest`
- **Container Start Command**:**留空**(用镜像自带 entrypoint,它会起 Ollama + Open WebUI)
- **Expose HTTP Ports**:`8080`(Open WebUI)、`11434`(Ollama)
- **Environment Variables**(Secrets):
  ```
  HF_USERNAME = peterzh6
  HF_DATASET  = ollama_chatting
  HF_TOKEN    = <你的 HF Write token>
  ```
- GPU:聊天选 1× A40 即可。

## 四、开 pod 后

终端一条命令(脚本仍从 HF 拉最新版;这镜像已预装 hf,所以脚本里那步 `pip install` 会秒过):

```bash
curl -fsSL -H "Authorization: Bearer $HF_TOKEN" \
  "https://huggingface.co/datasets/$HF_USERNAME/$HF_DATASET/resolve/main/setup_llm.sh" | bash
```

然后浏览器开 8080,模型选 `uncensored` 开聊。

---

## 改了 Dockerfile 之后

`git commit` + `git push` 即可,Actions 自动重新构建推送。RunPod 下次开 pod 拉到新镜像。

## 备注:其实也可以完全不自建

如果你懒得维护这一层,RunPod 模板里直接填官方镜像 `ghcr.io/open-webui/open-webui:ollama`
也能用——只是运行时 `setup_llm.sh` 会自己 `pip install` 一下 hf(多花十几秒)。
自建这层的唯一好处就是把这点也省掉 + 镜像归你自己掌控。
