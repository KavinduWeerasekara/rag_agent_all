-- Enable the pgvector extension to work with embedding vectors
CREATE EXTENSION IF NOT EXISTS vector;

-- Create a table to store your documents
CREATE TABLE IF NOT EXISTS documents (
  id bigserial primary key,
  content text, -- corresponds to Document.pageContent
  metadata jsonb, -- corresponds to Document.metadata
  embedding vector(768) -- 768 works for nomic-embed-text (Ollama)
);

-- Create a function to search for documents
CREATE OR REPLACE FUNCTION match_documents (
  query_embedding vector(768), -- Use 768 for the nomic-embed-text or other similar models
  match_count int default 5,  -- Set a default match count (or null for unlimited)
  filter jsonb DEFAULT '{}'   -- Optional filter for metadata
) RETURNS TABLE (
  id bigint,
  content text,
  metadata jsonb,
  similarity double precision  -- Use double precision for high-dimensional similarity
)
LANGUAGE plpgsql
AS $$
BEGIN
  -- Return the query results based on cosine similarity between query_embedding and stored embedding
  RETURN QUERY
  SELECT
    id,
    content,
    metadata,
    1 - (documents.embedding <=> query_embedding) AS similarity  -- Cosine similarity formula
  FROM documents
  WHERE metadata @> filter  -- Filter results based on metadata (optional)
  ORDER BY documents.embedding <=> query_embedding  -- Sort by similarity
  LIMIT match_count;  -- Limit the number of results based on match_count
END;
$$;
