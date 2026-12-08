-- migrate:up
CREATE TABLE chunks (
    chunk_id UUID  PRIMARY KEY  DEFAULT gen_random_uuid(),
    document_id UUID NOT NULL,
    chunk_index INT NOT NULL
        CHECK (chunk_index >= 0),
    page INT NOT NULL
        CHECK (page >= 1),
    content TEXT NOT NULL,
    embedding VECTOR(768) NOT NULL,
    embedding_model TEXT NOT NULL,
    CONSTRAINT uq_chunks_document_chunk_index UNIQUE (document_id, chunk_index),
    CONSTRAINT fk_document_id FOREIGN KEY (document_id) REFERENCES documents(document_id) ON DELETE CASCADE

);

CREATE INDEX chunks_embedding_hnsw_idx ON chunks USING hnsw (embedding vector_cosine_ops);


-- migrate:down
DROP TABLE IF EXISTS chunks;

