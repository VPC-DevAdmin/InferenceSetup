# TEI — Text Embedding Inference

Text Embedding Inference (TEI) is a high-performance inference service developed by Hugging Face for generating consistent, production-grade vector embeddings from text. It is designed for semantic search, retrieval-augmented generation (RAG), vector database integration, and AI assistants that rely on dense text representations.

For detailed specifications, supported models, licensing, benchmarks, and operational guidance, refer to the official Hugging Face documentation: **Official TEI Documentation**

https://huggingface.co/BAAI/bge-large-en-v1.5

This model exposes embeddings only; we do not distribute model weights.
Ensure compliance with the licensing requirements of any embedding model you configure with TEI.

### Model Attribution

**Developer:** Hugging Face

**purpose:** High-accuracy reasoning, dialogue, and code generation

**Modalities:**	Text → Embedding vector

**Max Context:** Model-dependent (typically 4K–100K tokens)

**License:** Model-specific (TEI engine itself is open-source under Apache 2.0)

### Usage Notice

**By using this deployment, you agree that:**

- Prompts are processed via a selected embedding model running under TEI
- You will comply with the model-specific license (commercial restrictions may apply)
- Embeddings must not be used in violation of data-privacy and PII policies
- Outputs may require dimensionality/configuration alignment with your vector store

### Intended Applications

- Semantic search / document retrieval
- Retrieval-Augmented Generation pipelines (RAG)
- Personalization & recommendation systems
- Cluster analysis and text classification
- Embedding-powered enterprise chatbots
- Knowledge base indexing and similarity scoring

### Limitations

- Embeddings encode latent semantic meaning, not full understanding
- Quality depends heavily on model selection and domain match
- Not intended for direct natural language generation
- Security, bias, and license limitations vary by model

### References

Benchmarks: https://huggingface.co/blog/tei

Source Repository: https://github.com/huggingface/text-embeddings-inference



