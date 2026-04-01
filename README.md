# Система семантического анализа текстов (Базовый RAG)

### Рабочая директория:
```
/rag_semantic_system          # Корневая директория проекта
├── /api_gateway              # Точка входа для маршрутизации пользовательских запросов
├── /services                 # Директория с исходным кодом микросервисов
│   ├── /document_parser      # Сервис извлечения текста из документов (PDF, DOCX)
│   ├── /vectorization        # Сервис векторизации текста (генерация эмбеддингов)
│   └── /llm_orchestrator     # Сервис формирования промптов и взаимодействия с LLM
├── /infrastructure           # Конфигурационные файлы для развертывания (например, Docker)
├── .gitignore                # Правила игнорирования файлов для Git
├── README.md                 # Общая документация по запуску системы
└── requirements.txt          # Файл с перечнем используемых библиотек и зависимостей
```

### Структура базы данных
```sql
-- 1. Справочник ролей пользователей
CREATE TABLE user_roles (
    id SERIAL PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL,
    description VARCHAR(255),
    max_daily_requests INT NOT NULL DEFAULT 100,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Справочник статусов обработки документов
CREATE TABLE processing_statuses (
    id SERIAL PRIMARY KEY,
    status_name VARCHAR(50) NOT NULL,
    is_terminal BOOLEAN NOT NULL DEFAULT FALSE,
    description VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. Справочник поддерживаемых LLM моделей
CREATE TABLE llm_models (
    id SERIAL PRIMARY KEY,
    provider_name VARCHAR(100) NOT NULL,
    model_name VARCHAR(100) NOT NULL UNIQUE,
    max_context_tokens INT NOT NULL,
    is_fallback BOOLEAN NOT NULL DEFAULT FALSE,
    cost_per_1k_tokens DECIMAL(10, 4) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 4. Справочник тегов для классификации
CREATE TABLE tags (
    id SERIAL PRIMARY KEY,
    tag_name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255),
    created_by INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 5. Таблица пользователей системы
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    role_id INT NOT NULL REFERENCES user_roles(id),
    username VARCHAR(100) NOT NULL UNIQUE,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    last_login_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 6. Ключи доступа для внешней интеграции
CREATE TABLE api_keys (
    id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    key_hash VARCHAR(255) NOT NULL,
    expires_at TIMESTAMP,
    is_revoked BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 7. Реестр загруженных документов
CREATE TABLE documents (
    id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(id),
    status_id INT NOT NULL REFERENCES processing_statuses(id),
    file_name VARCHAR(255) NOT NULL,
    file_hash VARCHAR(255) NOT NULL UNIQUE,
    file_path VARCHAR(500) NOT NULL,
    file_size_bytes BIGINT NOT NULL,
    mime_type VARCHAR(100) NOT NULL,
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 8. Связующая таблица для документов и тегов (M:M)
CREATE TABLE document_tags (
    id SERIAL PRIMARY KEY,
    document_id INT NOT NULL REFERENCES documents(id) ON DELETE CASCADE,
    tag_id INT NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
    assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 9. Фрагменты текста для векторизации
CREATE TABLE document_chunks (
    id SERIAL PRIMARY KEY,
    document_id INT NOT NULL REFERENCES documents(id) ON DELETE CASCADE,
    chunk_index INT NOT NULL,
    chunk_text TEXT NOT NULL,
    token_count INT,
    vector_db_id VARCHAR(255),
    is_processed BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 10. Сессии пользовательских диалогов
CREATE TABLE chat_sessions (
    id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    session_title VARCHAR(255),
    is_active BOOLEAN DEFAULT TRUE,
    context_window_size INT NOT NULL DEFAULT 5,
    user_agent VARCHAR(255),
    ip_address VARCHAR(45),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 11. История сообщений (Промпты и ответы LLM)
CREATE TABLE messages (
    id SERIAL PRIMARY KEY,
    session_id INT NOT NULL REFERENCES chat_sessions(id) ON DELETE CASCADE,
    model_id INT NOT NULL REFERENCES llm_models(id),
    role_type VARCHAR(50) NOT NULL, -- 'user', 'assistant', 'system'
    content TEXT NOT NULL,
    prompt_tokens INT DEFAULT 0,
    completion_tokens INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```