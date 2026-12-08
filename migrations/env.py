from alembic import context
from app.database import engine


def run_migrations_offline():
    context.configure(
        url=engine.url.render_as_string(hide_password=False),
        literal_binds=True,
        version_table_schema="rag",
    )

    with context.begin_transaction():
        context.run_migrations()


def run_migrations_online():
    with engine.connect() as connection:
        context.configure(
            connection=connection,
            version_table_schema="rag",
        )

        with context.begin_transaction():
            context.run_migrations()


if context.is_offline_mode():
    run_migrations_offline()
else:
    run_migrations_online()
