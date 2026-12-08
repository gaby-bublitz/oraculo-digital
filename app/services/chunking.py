from hashlib import sha256


def create_chunks(
    sections: list[dict],
    chunk_size: int = 800,
    overlap: int = 120,
) -> list[dict]:

    if not 0 <= overlap < chunk_size:
        raise ValueError("Invalid chunk configuration")

    chunks = []

    for section in sections:
        content = " ".join(
            section["content"].split()
        )

        start = 0

        while start < len(content):
            end = min(start + chunk_size, len(content))

            if end < len(content):
                boundary = content.rfind(
                    " ", start + chunk_size // 2, end
                )

                if boundary > start:
                    end = boundary

            chunk = content[start:end].strip()

            if chunk:
                chunks.append({
                    "chunk_index": len(chunks),
                    "content": chunk,
                    "content_hash": sha256(
                        chunk.encode("utf-8")
                    ).hexdigest(),
                    "locator": section.get("locator"),
                })

            if end == len(content):
                break

            start = max(start + 1, end - overlap)

    return chunks
