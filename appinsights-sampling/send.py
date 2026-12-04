"""要求（SERVER のスパン）を決まった数だけ Application Insights に送る。

使い方: python send.py <件数> <1 秒あたりの件数>
接続文字列は環境変数 APPLICATIONINSIGHTS_CONNECTION_STRING から読む。
サンプラーは環境変数 OTEL_TRACES_SAMPLER / OTEL_TRACES_SAMPLER_ARG で選ぶ（未設定なら既定）。
クラウド ロール名は OTEL_SERVICE_NAME で付ける（実行ごとに変えて見分ける）。
50 件に 1 件は 500 エラーにする。
"""
import sys
import time

from microsoft.opentelemetry import use_microsoft_opentelemetry

use_microsoft_opentelemetry(enable_azure_monitor=True)

from opentelemetry import trace  # noqa: E402
from opentelemetry.trace import SpanKind, Status, StatusCode  # noqa: E402

total = int(sys.argv[1]) if len(sys.argv) > 1 else 1000
rate = float(sys.argv[2]) if len(sys.argv) > 2 else 50.0
tracer = trace.get_tracer("sp-demo")

start = time.time()
for i in range(total):
    error = (i % 50 == 49)
    with tracer.start_as_current_span("GET /api/items", kind=SpanKind.SERVER) as span:
        span.set_attribute("http.request.method", "GET")
        span.set_attribute("url.path", "/api/items")
        span.set_attribute("url.scheme", "https")
        span.set_attribute("http.response.status_code", 500 if error else 200)
        if error:
            span.set_status(Status(StatusCode.ERROR))
    wait = start + (i + 1) / rate - time.time()
    if wait > 0:
        time.sleep(wait)

trace.get_tracer_provider().force_flush()
print(f"sent={total} errors={total // 50} seconds={time.time() - start:.1f} "
      f"end={time.strftime('%H:%M:%S')}")
