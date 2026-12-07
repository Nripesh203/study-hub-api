-- migrate:up
CREATE TABLE documents (
    document_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    course_id UUID NOT NULL,
    filename TEXT NOT NULL,
    storage_path TEXT NOT NULL,
    status TEXT  NOT NULL DEFAULT 'uploaded'
        CHECK (status IN ('uploaded', 'processing', 'ready', 'failed')),
    error_message TEXT,
    page_count INT 
        CHECK (page_count > 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_course_id FOREIGN KEY (course_id) REFERENCES courses(course_id) ON DELETE CASCADE
    

);

CREATE INDEX documents_course_id_idx ON documents(course_id);


-- migrate:down
DROP TABLE IF EXISTS documents;

