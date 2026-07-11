create table franqueadoras
(
    id         uuid         not null default gen_random_uuid(),
    nome       varchar(150) not null,
    cnpj       varchar(14)  not null,
    created_at timestamptz  not null default now(),

    constraint pk_franqueadoras primary key (id),
    constraint uq_franqueadoras_cnpj unique (cnpj)
);

create table enderecos
(
    id           uuid         not null default gen_random_uuid(),
    cidade       varchar(100) not null,
    estado_sigla varchar(2)   not null,
    pais         varchar(100) not null,
    cep          varchar(8)   not null,

    constraint pk_enderecos primary key (id)
);

create table franquias
(
    id              uuid         not null default gen_random_uuid(),
    franqueadora_id uuid         not null,
    nome            varchar(150) not null,
    endereco_id     uuid         not null,
    status          varchar(10)  not null default 'ativo',
    data_abertura   timestamptz  not null default now(),

    constraint pk_franquias primary key (id),
    constraint uq_franquia_franqueadora unique (id, franqueadora_id),
    constraint fk_franqueadora foreign key (franqueadora_id) references franqueadoras (id),
    constraint fk_endereco foreign key (endereco_id) references enderecos (id),
    constraint chk_status check ( status in ('ativo', 'inativo') )
);

create table cargos
(
    id              uuid         not null default gen_random_uuid(),
    franqueadora_id uuid         not null,
    descricao       varchar(100) not null,

    constraint pk_cargos primary key (id),
    constraint fk_franqueadora foreign key (franqueadora_id) references franqueadoras (id),
    constraint uq_cargo_franqueadora unique (id, franqueadora_id)
);

create table funcionarios
(
    id              uuid           not null default gen_random_uuid(),
    franqueadora_id uuid           not null,
    franquia_id     uuid           not null,
    nome            varchar(150)   not null,
    cargo_id        uuid           not null,
    salario         numeric(10, 2) not null,
    data_admissao   timestamptz    not null default now(),
    data_demissao   timestamptz,
    status          varchar(10)    not null default 'ativo',

    constraint pk_funcionarios primary key (id),
    constraint fk_franqueadora foreign key (franqueadora_id) references franqueadoras (id),
    constraint fk_franquia foreign key (franquia_id) references franquias (id),
    constraint fk_cargo_franqueadora foreign key (cargo_id, franqueadora_id) references cargos (id, franqueadora_id),
    constraint chk_salario check ( salario > 0 ),
    constraint chk_data_demissao check ( data_demissao is null or status = 'inativo' ),
    constraint chk_status check ( status in ('ativo', 'inativo') )
);

create table produtos
(
    id              uuid           not null default gen_random_uuid(),
    franqueadora_id uuid           not null,
    descricao       varchar(250)   not null,
    preco_padrao    numeric(10, 2) not null,
    sku             varchar(50)    not null,

    constraint pk_produtos primary key (id),
    constraint uq_produto_franqueadora unique (id, franqueadora_id),
    constraint fk_franqueadora foreign key (franqueadora_id) references franqueadoras (id),
    constraint chk_preco_padrao check ( preco_padrao > 0 ),
    constraint uq_sku unique (franqueadora_id, sku)
);

create table estoques
(
    franqueadora_id uuid not null,
    franquia_id     uuid not null,
    produto_id      uuid not null,
    quantidade      int  not null,

    constraint pk_estoques primary key (franquia_id, produto_id),
    constraint fk_franquia_franqueadora foreign key (franquia_id, franqueadora_id)
        references franquias (id, franqueadora_id),
    constraint fk_produto_franqueadora foreign key (produto_id, franqueadora_id)
        references produtos (id, franqueadora_id),
    constraint chk_quantidade check ( quantidade >= 0 )
);

create table movimentacoes_estoque
(
    id                uuid        not null default gen_random_uuid(),
    franqueadora_id   uuid        not null,
    franquia_id       uuid        not null,
    produto_id        uuid        not null,
    tipo              varchar(10) not null,
    quantidade        int         not null,
    data_movimentacao timestamptz not null default now(),
    motivo            text        not null,

    constraint pk_movimentacoes_estoque primary key (id),
    constraint fk_franquia_franqueadora foreign key (franquia_id, franqueadora_id)
        references franquias (id, franqueadora_id),
    constraint fk_produto_franqueadora foreign key (produto_id, franqueadora_id)
        references produtos (id, franqueadora_id),
    constraint chk_tipo check ( tipo in ('entrada', 'saida', 'ajuste') ),
    constraint chk_quantidade check ( quantidade > 0 )
);

create table lancamentos_financeiros_categorias
(
    id              uuid         not null default gen_random_uuid(),
    franqueadora_id uuid         not null,
    descricao       varchar(150) not null,

    constraint pk_lancamentos_financeiros_categorias primary key (id),
    constraint fk_franqueadora foreign key (franqueadora_id) references franqueadoras (id),
    constraint uq_categoria_franqueadora unique (id, franqueadora_id)
);

create table lancamentos_financeiros
(
    id              uuid           not null default gen_random_uuid(),
    franqueadora_id uuid           not null,
    franquia_id     uuid,
    tipo            varchar(10)    not null,
    categoria_id    uuid           not null,
    valor           decimal(10, 2) not null,
    data_lancamento timestamptz    not null default now(),
    descricao       text           not null,

    constraint pk_lancamentos_financeiros primary key (id),
    constraint fk_franqueadora foreign key (franqueadora_id) references franqueadoras (id),
    constraint fk_franquia_franqueadora foreign key (franquia_id, franqueadora_id) references franquias (id, franqueadora_id),
    constraint fk_categoria_franqueadora foreign key (categoria_id, franqueadora_id) references lancamentos_financeiros_categorias (id, franqueadora_id),
    constraint chk_tipo check ( tipo in ('entrada', 'saida') ),
    constraint chk_valor check ( valor > 0 )
);