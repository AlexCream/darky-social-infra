// MongoDB initialization script

db = db.getSiblingDB('darky');

db.createUser({
	user: "darky",
	pwd: "pass",
	roles: [{role:"readWrite", db: "darky"}]
});

db.createCollection("posts");

db.posts.insertOne(
  {
    author_id: 101, // ID del autor en MySQL
    title: "Primer Post: Bienvenida a DARKY",
    slug: "primer-post-bienvenida-a-darky",
    content_body: "<h1>¡Bienvenidos!</h1><p>Este es el primer post del nuevo blog social DARKY. Aquí compartiremos contenido extenso.</p>",
    tags: ["bienvenida", "inicio", "darky"],
    state: "published",
    metadata: {
      views: 0,
      total_score: 0,
      total_reports: 0
    },
    dates: {
      published_at: new Date(),
      created_at: new Date(),
      updated_at: new Date()
    }
  }
)

// Indexar por autor y fecha de publicación (descendente)
db.posts.createIndex( { "author_id": 1, "dates.published_at": -1, "state": 1 } )

// Índice único para el slug de la URL
db.posts.createIndex( { "slug": 1 }, { unique: true } )

// Índice de texto completo para búsquedas de usuario
db.posts.createIndex( { "title": "text", "tags": "text", "content_body": "text" } )

print('Initializing MongoDB');

print('MongoDB initialization completed successfully!');
