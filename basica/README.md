# Laboratorio 1B MongoDB - Parte básica

## Preparación del entorno y carga de datos

### 1) Levantar MongoDB con Docker Compose

Desde la raíz del laboratorio (`Laboratorio 1B. MongoDB`):

```bash
docker compose up -d
```

> Nota importante: la restauración del backup ya se hace automáticamente al levantar `docker compose` (script en `mongo-init/` montado en `/docker-entrypoint-initdb.d`).
> No es necesario copiar archivos con `docker cp` ni ejecutar `mongorestore` manualmente.
>
> Esto equivale a hacerlo manualmente así:
>
> ```bash
> # 1) Entrar al contenedor
> docker exec -it my-mongodb bash
>
> # 2) Ir al directorio donde están los ficheros del backup
> cd /opt/app
>
> # 3) Restaurar la base de datos airbnb
> mongorestore --drop --db airbnb .
> ```

### 2) Comprobar que la base está restaurada (verificación)

```bash
docker exec -it my-mongodb bash
mongosh
show dbs
use airbnb
show collections
db.listingsAndReviews.find().limit(3)
```

### 3) (Opcional) Restauración manual si hiciera falta

Solo en caso de querer forzar una restauración manual:

```bash
docker exec -it my-mongodb bash
cd /opt/app
mongorestore --drop --db airbnb .
```

## Introducción

### Pregunta

Si montaras un sitio real, ¿qué posibles problemas potenciales ves a como está almacenada la información?

### Respuesta

- Hay datos con formatos no totalmente homogéneos (por ejemplo campos opcionales ausentes y valores nulos), lo que complica filtros y validaciones.
- Parte de la información está muy anidada y eso puede hacer más costosas algunas consultas si no se diseñan índices específicos.
- Si el dataset viene de scraping, puede haber datos incompletos, inconsistentes o desactualizados.
- En un entorno real habría que definir validaciones de esquema, procesos de limpieza y políticas de calidad de datos.

## Obligatorio

### Consultas

### Enunciado

Saca en una consulta cuántos alojamientos hay en España.

```js
db.listingsAndReviews.countDocuments({
  "address.country": "Spain"
});
```

### Enunciado

Lista los 10 primeros alojamientos de España:
- Ordenados por precio de forma ascendente.
- Sólo muestra: nombre, precio, camas y la localidad (`address.market`).

```js
db.listingsAndReviews
  .find(
    { "address.country": "Spain" },
    { _id: 0, name: 1, price: 1, beds: 1, "address.market": 1 }
  )
  .sort({ price: 1 })
  .limit(10);
```

## Filtrando

### Enunciado

Queremos viajar cómodos, somos 4 personas y queremos:
- 4 camas.
- Dos cuartos de baño o más.
- Sólo muestra: nombre, precio, camas y baños.

```js
db.listingsAndReviews.find(
  {
    beds: 4,
    bathrooms: { $gte: 2 }
  },
  {
    _id: 0,
    name: 1,
    price: 1,
    beds: 1,
    bathrooms: 1
  }
);
```

### Enunciado

A los requisitos anteriores, añadir que el alojamiento tenga wifi.
- Sólo muestra: nombre, precio, camas, baños y servicios (`amenities`).

```js
db.listingsAndReviews.find(
  {
    beds: 4,
    bathrooms: { $gte: 2 },
    amenities: "Wifi"
  },
  {
    _id: 0,
    name: 1,
    price: 1,
    beds: 1,
    bathrooms: 1,
    amenities: 1
  }
);
```

### Enunciado

Además, que permitan mascota (`Pets allowed`).
- Sólo muestra: nombre, precio, camas, baños y servicios (`amenities`).

```js
db.listingsAndReviews.find(
  {
    beds: 4,
    bathrooms: { $gte: 2 },
    amenities: { $all: ["Wifi", "Pets allowed"] }
  },
  {
    _id: 0,
    name: 1,
    price: 1,
    beds: 1,
    bathrooms: 1,
    amenities: 1
  }
);
```

### Enunciado

Estamos entre Barcelona o Portugal, con:
- Precio <= 50.
- Rating (`review_scores.review_scores_rating`) >= 88.
- Sólo muestra: nombre, precio, camas, baños, rating, localidad y país.

```js
db.listingsAndReviews.find(
  {
    price: { $lte: NumberDecimal("50") },
    "review_scores.review_scores_rating": { $gte: 88 },
    $or: [
      { "address.market": "Barcelona" },
      { "address.country": "Portugal" }
    ]
  },
  {
    _id: 0,
    name: 1,
    price: 1,
    beds: 1,
    bathrooms: 1,
    "review_scores.review_scores_rating": 1,
    "address.market": 1,
    "address.country": 1
  }
);
```

### Enunciado

Además, queremos que el huésped sea superhost (`host.host_is_superhost`) y sin depósito de seguridad (`security_deposit`).
- Sólo muestra: nombre, precio, camas, baños, rating, superhost, depósito, localidad y país.

```js
db.listingsAndReviews.find(
  {
    price: { $lte: NumberDecimal("50") },
    "review_scores.review_scores_rating": { $gte: 88 },
    $or: [
      { "address.market": "Barcelona" },
      { "address.country": "Portugal" }
    ],
    "host.host_is_superhost": true,
    $or: [
      { security_deposit: { $exists: false } },
      { security_deposit: null },
      { security_deposit: NumberDecimal("0") },
      { security_deposit: "0.00" }
    ]
  },
  {
    _id: 0,
    name: 1,
    price: 1,
    beds: 1,
    bathrooms: 1,
    "review_scores.review_scores_rating": 1,
    "host.host_is_superhost": 1,
    security_deposit: 1,
    "address.market": 1,
    "address.country": 1
  }
);
```

## Agregaciones

### Enunciado

Mostrar los alojamientos de España con:
- Nombre.
- Localidad (string).
- Precio.

```js
db.listingsAndReviews.aggregate([
  { $match: { "address.country": "Spain" } },
  {
    $project: {
      _id: 0,
      nombre: "$name",
      localidad: "$address.market",
      precio: "$price"
    }
  }
]);
```

### Enunciado

Saber cuántos alojamientos hay disponibles por país.

```js
db.listingsAndReviews.aggregate([
  {
    $group: {
      _id: "$address.country",
      totalAlojamientos: { $sum: 1 }
    }
  },
  { $sort: { totalAlojamientos: -1 } }
]);
```
