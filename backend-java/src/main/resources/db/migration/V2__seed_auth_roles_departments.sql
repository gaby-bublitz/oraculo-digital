INSERT INTO auth.departments (id, name, active) VALUES
    ('11111111-1111-4111-8111-111111111101', 'Engenharia', TRUE),
    ('11111111-1111-4111-8111-111111111102', 'Produto', TRUE),
    ('11111111-1111-4111-8111-111111111103', 'Operacoes', TRUE)
ON CONFLICT (name) DO NOTHING;

INSERT INTO auth.roles (id, name, description) VALUES
    ('22222222-2222-4222-8222-222222222201', 'ADMIN', 'Acesso administrativo ao cadastro de usuarios e fontes'),
    ('22222222-2222-4222-8222-222222222202', 'TECH_LEAD', 'Lideranca tecnica com acesso a documentos restritos do departamento'),
    ('22222222-2222-4222-8222-222222222203', 'COLABORADOR', 'Acesso padrao a base de conhecimento interna')
ON CONFLICT (name) DO NOTHING;