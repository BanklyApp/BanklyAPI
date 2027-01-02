CREATE TABLE users (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    email VARCHAR(255) NOT NULL CONSTRAINT chk_users_email_uq UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    phone VARCHAR(15) NOT NULL UNIQUE,
    role VARCHAR(30) NOT NULL CONSTRAINT chk_users_role CHECK ( role in ('ROLE_USER', 'ROLE_ADMIN') ),
    status VARCHAR(30) NOT NULL CONSTRAINT chk_users_status CHECK ( status in ('ACTIVE', 'BLOCKED') ),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE accounts (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT,
    type VARCHAR(30) NOT NULL
        CONSTRAINT chk_accounts_type CHECK ( type in ('DEBIT_CARD', 'CREDIT_CARD', 'JAR', 'SYSTEM') ),
    number VARCHAR(50) CONSTRAINT chk_accounts_number_uq UNIQUE,
    title VARCHAR(50),
    color VARCHAR(30),
    icon_key VARCHAR(30),
    target_amount NUMERIC(19,2),
    credit_limit NUMERIC(19,2),
    balance NUMERIC(19,2) NOT NULL DEFAULT 0,
    cashback_balance NUMERIC(19,2) NOT NULL DEFAULT 0,
    currency VARCHAR(3) NOT NULL
        CONSTRAINT chk_accounts_currency CHECK ( currency in ('UAH') ),
    status VARCHAR(30) NOT NULL
        CONSTRAINT chk_accounts_status CHECK ( status in ('ACTIVE', 'FROZEN', 'BLOCKED', 'CLOSED') ),
    expires_at DATE,
    version INT DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_accounts_user FOREIGN KEY (user_id) REFERENCES users(id),
    CONSTRAINT chk_debit_card_columns
        CHECK (type <> 'DEBIT_CARD' OR (user_id IS NOT NULL AND number IS NOT NULL and expires_at IS NOT NULL)),
    CONSTRAINT chk_jar_columns
        CHECK (type <> 'JAR' OR (user_id IS NOT NULL AND title IS NOT NULL and icon_key IS NOT NULL)),
    CONSTRAINT chk_system_columns
        CHECK (type <> 'SYSTEM' OR (user_id IS NULL)),
    CONSTRAINT chk_debit_card_balance CHECK (type <> 'DEBIT_CARD' OR balance >= 0),
    CONSTRAINT chk_jar_balance CHECK (type <> 'JAR' OR balance >= 0)
);

CREATE INDEX idx_accounts_user_id ON accounts(user_id);