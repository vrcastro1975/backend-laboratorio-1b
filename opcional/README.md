# Laboratorio 1B MongoDB - Parte opcional

## Opcional

### Enunciado

Queremos saber el precio medio de alquiler de Airbnb en España.

```js
db.listingsAndReviews.aggregate([
  {
    $match: {
      "address.country": "Spain",
      price: { $ne: null }
    }
  },
  {
    $group: {
      _id: "$address.country",
      precioMedio: { $avg: "$price" }
    }
  },
  {
    $project: {
      _id: 0,
      pais: "$_id",
      precioMedio: { $round: ["$precioMedio", 2] }
    }
  }
]);
```

### Enunciado

¿Y si quisiéramos hacer lo anterior, pero por países?

```js
db.listingsAndReviews.aggregate([
  {
    $match: {
      price: { $ne: null },
      "address.country": { $ne: null }
    }
  },
  {
    $group: {
      _id: "$address.country",
      precioMedio: { $avg: "$price" }
    }
  },
  {
    $project: {
      _id: 0,
      pais: "$_id",
      precioMedio: { $round: ["$precioMedio", 2] }
    }
  },
  { $sort: { precioMedio: -1 } }
]);
```

### Enunciado

Repite los mismos pasos para calcular el precio medio de alquiler, agrupando también por número de habitaciones.

```js
db.listingsAndReviews.aggregate([
  {
    $match: {
      price: { $ne: null },
      "address.country": { $ne: null },
      bedrooms: { $ne: null }
    }
  },
  {
    $group: {
      _id: {
        pais: "$address.country",
        habitaciones: "$bedrooms"
      },
      precioMedio: { $avg: "$price" }
    }
  },
  {
    $project: {
      _id: 0,
      pais: "$_id.pais",
      habitaciones: "$_id.habitaciones",
      precioMedio: { $round: ["$precioMedio", 2] }
    }
  },
  { $sort: { precioMedio: -1 } }
]);
```

## Desafío

### Enunciado

Top 5 de alojamientos más caros en España, mostrando:
- Nombre.
- Precio.
- Número de habitaciones.
- Número de camas.
- Número de baños.
- Ciudad.
- Servicios como string (en vez de array).

```js
db.listingsAndReviews.aggregate([
  { $match: { "address.country": "Spain" } },
  { $sort: { price: -1 } },
  { $limit: 5 },
  {
    $project: {
      _id: 0,
      nombre: "$name",
      precio: "$price",
      numeroHabitaciones: "$bedrooms",
      numeroCamas: "$beds",
      numeroBanos: "$bathrooms",
      ciudad: "$address.market",
      servicios: {
        $reduce: {
          input: "$amenities",
          initialValue: "",
          in: {
            $concat: [
              "$$value",
              { $cond: [{ $eq: ["$$value", ""] }, "", ", "] },
              "$$this"
            ]
          }
        }
      }
    }
  }
]);
```

## Nota

Todas las consultas se han probado contra la base restaurada `airbnb` en el contenedor `my-mongodb`.

## Cierre del entorno

Al terminar las consultas, puedes cerrar todo con estos pasos:

### 1) Salir de `mongosh`

```bash
exit
```

### 2) Salir del contenedor

```bash
exit
```

### 3) Parar contenedores y borrar volumen de datos

Desde la raíz del laboratorio (`Laboratorio 1B. MongoDB`):

```bash
docker compose down -v
```

Con `-v` también se elimina el volumen, así que en el próximo `docker compose up -d` se volverá a restaurar automáticamente la base de datos desde el backup.
