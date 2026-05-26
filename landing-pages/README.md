# Landing Pages — Housemap

Landing pages white-label para empreendimentos imobiliários Housemap.

## Estrutura

```
landing-pages/
  .design-system/        ← Cópia local do Design System (fonte de verdade)
    colors_and_type.css     tokens, cores, tipografia
    fonts/                  Nunito Sans
    assets/                 logos, ícones
  shared/                ← CSS + logos compartilhados entre LPs
    styles-1~4.css
    logos (.svg)
  casa/                  ← Casa Jardim · Itacaré, BA
  predio/                ← Gorges Residence · Salvador, BA
  loteamento/            ← Reserva do Vale · Jequié, BA
  sync-ds.sh             ← Script para sincronizar com o Design System
  deploy.sh              ← Script para push no GitHub
```

## Design System

Este projeto depende do **Housemap Design System** como fonte de verdade.
A pasta `.design-system/` contém uma cópia local dos arquivos necessários.

### Sincronizar com o DS

Quando o Design System for atualizado, rode:

```bash
cd landing-pages
chmod +x sync-ds.sh
./sync-ds.sh /caminho/para/design-system
```

Ou, se os projetos estão lado a lado:

```bash
./sync-ds.sh ../design-system
```

## Deploy

```bash
chmod +x deploy.sh
./deploy.sh
```
