# 独立清洗器镜像：python3.12 + ffmpeg/ffprobe，只跑 checker.py
# checker.py 通过 compose 卷挂载进容器（./checker/checker.py:/checker.py:ro），
# 改代码不用重新构建镜像，重启容器即可生效。
FROM python:3.12-alpine

# apk 在国内拉 ffmpeg 经常卡死：阿里 → 清华 → 官方 三次重试，任一成功即停
RUN for repo in \
      "https://mirrors.aliyun.com/alpine/v3.20/main" \
      "https://mirrors.tuna.tsinghua.edu.cn/alpine/v3.20/main" \
      "" ; do \
      if [ -n "$repo" ]; then apk add --no-cache --repository "$repo" ffmpeg curl && break ; \
      else apk add --no-cache ffmpeg curl && break ; fi ; \
    done

COPY checker/checker.py /checker.py

ENV OUT_DIR=/output \
    SERVE_PORT=8080 \
    TZ=Asia/Shanghai

EXPOSE 8080

HEALTHCHECK --interval=2m --timeout=15s --start-period=30m --retries=3 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:${SERVE_PORT}/progress.json || curl -fsS -o /dev/null http://127.0.0.1:${SERVE_PORT}/status.json || exit 1

CMD ["python3", "/checker.py"]
