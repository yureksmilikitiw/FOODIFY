# ERD FOODIFY

```mermaid
erDiagram
    USERS ||--o{ PESANAN : membuat
    KATEGORI ||--o{ PRODUK : memiliki
    PESANAN ||--|{ DETAIL_PESANAN : terdiri_dari
    PRODUK ||--o{ DETAIL_PESANAN : dipesan

    USERS {
        int id PK
        varchar nama
        varchar email
        text kata_sandi
        varchar peran
    }
    KATEGORI {
        int id PK
        varchar nama
    }
    PRODUK {
        int id PK
        varchar nama
        text deskripsi
        numeric harga
        int stok
        int kategori_id FK
        varchar gambar
    }
    PESANAN {
        int id PK
        int user_id FK
        numeric total_harga
        text alamat
        varchar status
    }
    DETAIL_PESANAN {
        int id PK
        int pesanan_id FK
        int produk_id FK
        int jumlah
        numeric harga_satuan
    }
```
