from io import BytesIO

from pypdf import PdfReader
from docx import Document


MAX_FILE_SIZE = 10 * 1024 * 1024


def extract_content(
    content: bytes,
    media_type: str,
) -> list[dict]:

    if not content:
        raise ValueError("Empty content")

    if len(content) > MAX_FILE_SIZE:
        raise ValueError("File too large")

    media_type = media_type.split(";")[0].strip().lower()
    sections = []

    if media_type == "application/pdf":
        reader = PdfReader(BytesIO(content))

        for number, page in enumerate(reader.pages, 1):
            sections.append({
                "content": page.extract_text() or "",
                "locator": f"p. {number}",
            })

    elif media_type == (
        "application/vnd.openxmlformats-"
        "officedocument.wordprocessingml.document"
    ):
        document = Document(BytesIO(content))

        sections.append({
            "content": "\n".join(
                p.text for p in document.paragraphs
            ),
            "locator": "Documento",
        })

    elif media_type == "text/plain":
        sections.append({
            "content": content.decode("utf-8"),
            "locator": "Texto",
        })

    else:
        raise ValueError("Unsupported media type")

    sections = [
        section for section in sections
        if section["content"].strip()
    ]

    if not sections:
        raise ValueError("No extractable text")

    return sections
