FROM alpine:3.20

# weasyprint, markdown parser 4 python, bash and DejaVu font (for cyrillic)
RUN apk add --no-cache \
    bash \
    weasyprint \
    py3-markdown \
    font-dejavu \
    ttf-liberation

WORKDIR /data

# base CSS-template
COPY <<EOF /opt/resume.css
@page {
  size: A4;
  margin: 18mm 20mm;
}
body {
  font-family: "DejaVu Sans", "Liberation Sans", sans-serif;
  font-size: 9.5pt;
  line-height: 1.45;
  color: #1f2328;
  margin: 0;
}
h1 { font-size: 16pt; font-weight: 700; margin: 0 0 10pt 0; color: #000000; }
h2 { font-size: 12pt; font-weight: 700; margin: 14pt 0 6pt 0; color: #000000; page-break-after: avoid; }
h3 { font-size: 10pt; font-weight: 700; margin: 10pt 0 3pt 0; page-break-after: avoid; }
p { margin: 0 0 5pt 0; }
ul, ol { margin: 3pt 0 8pt 0; padding-left: 16pt; }
li { margin-bottom: 2.5pt; }
a { color: #0969da; text-decoration: underline; }
EOF

# conversion script: Markdown -> HTML (UTF-8, tables, lists) -> PDF
COPY <<'EOF' /usr/local/bin/md2pdf
#!/bin/bash
set -e

INPUT="$1"
OUTPUT="${2:-${INPUT%.md}.pdf}"
FONT_SIZE="${3:-9.5pt}"

if [ -z "$INPUT" ]; then
  echo "Usage: md2pdf <input.md> [output.pdf] [font_size]"
  exit 1
fi

cp /opt/resume.css /tmp/style.css
echo "body { font-size: $FONT_SIZE; }" >> /tmp/style.css

# wrap the result of Markdown parsing into HTML5 (with UTF-8 encoding)
{
  echo '<!DOCTYPE html><html><head><meta charset="utf-8"></head><body>'
  python3 -m markdown -x extra -x sane_lists "$INPUT"
  echo '</body></html>'
} > /tmp/doc.html

# render PDF via WeasyPrint
weasyprint /tmp/doc.html "$OUTPUT" -s /tmp/style.css

echo "ready: $OUTPUT (fint size = $FONT_SIZE)"
EOF

RUN sed -i 's/\r$//' /usr/local/bin/md2pdf /opt/resume.css && \
    chmod +x /usr/local/bin/md2pdf

ENTRYPOINT ["md2pdf"]
