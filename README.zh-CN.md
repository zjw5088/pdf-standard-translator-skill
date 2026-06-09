# PDF Standard Translator Skill

这是一个 Codex Skill，用于把技术规范类 PDF 转换成高质量的中文翻译 PDF。

它覆盖完整流程：

1. 安装并验证 MinerU Open API CLI。
2. 配置个人 MinerU API Token。
3. 将 PDF 解析为 Markdown、JSON、HTML。
4. 对技术规范进行精准翻译。
5. 在生成 PDF 前审计公式、表格、单位和原始 TeX 标记。
6. 使用 Pandoc 与 Chrome/Edge 生成 HTML 和最终 PDF。

## 安装

把 skill 文件夹复制到你的 Codex skills 目录：

```powershell
Copy-Item -Recurse ".\pdf-standard-translator" "$env:USERPROFILE\.codex\skills\"
```

重启 Codex，然后这样调用：

```text
用 $pdf-standard-translator 解析这个 PDF，精确翻译成中文，并生成格式正确的 PDF
```

## 环境要求

- Windows PowerShell
- Python
- Pandoc
- Chrome 或 Edge
- MinerU Open API CLI
- 个人 MinerU API Token，用于高精度解析

安装 MinerU Open API CLI：

```powershell
irm https://cdn-mineru.openxlab.org.cn/open-api-cli/install.ps1 | iex
```

配置认证：

```powershell
& "$env:USERPROFILE\.mineru\bin\mineru-open-api.exe" auth
```

本仓库不包含任何 API Token 或用户本地配置。

## 典型流程

解析俄文技术规范 PDF：

```powershell
& "$env:USERPROFILE\.codex\skills\pdf-standard-translator\scripts\parse_with_mineru.ps1" `
  -InputPath "D:\work\source.pdf" `
  -OutputDir "D:\work\mineru_out" `
  -Language east_slavic `
  -Formats md,json,html
```

生成 PDF 前审计公式：

```powershell
python "$env:USERPROFILE\.codex\skills\pdf-standard-translator\scripts\audit_formula_rendering.py" `
  "D:\work\translation.md"
```

生成 HTML 和 PDF：

```powershell
& "$env:USERPROFILE\.codex\skills\pdf-standard-translator\scripts\build_translation_pdf.ps1" `
  -MarkdownPath "D:\work\translation.md" `
  -HtmlPath "D:\work\translation.html" `
  -PdfPath "D:\work\translation.pdf"
```

## 质量要求

正式翻译时应使用 MinerU Precision Extract，不要只用 Flash Extract。Flash Extract 适合快速预览，但可能会把图片、公式、表格替换成占位符，不适合作为最终翻译依据。

交付 PDF 前，至少要目视检查这些页面：

- 封面或标题页
- 第一处表格密集页
- 第一处公式密集页
- 附录公式页
- 参考文献或索引页

最终 Markdown 和 HTML 应通过公式审计，不应残留这些风险标记：

```text
<eq>
$...$
\frac
\sqrt
_ {
^ {
{3}/h
```

## 给小白的使用方式

如果你不懂命令行，可以直接把 PDF 发给 Codex，并这样说：

```text
用 $pdf-standard-translator 处理这个 PDF：先用 MinerU 解析，再精确翻译成中文，最后生成格式正确的 PDF。请检查所有公式和表格。
```

Codex 会按 skill 中的流程自动完成安装检查、解析、翻译、公式审计和 PDF 生成。你只需要提前配置好自己的 MinerU API Token。
