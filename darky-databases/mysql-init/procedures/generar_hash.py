from argon2 import PasswordHasher

# 1. Inicializamos el hasher
ph = PasswordHasher()

# 2. Tu contraseña en texto plano (la que usaría el usuario)
password_plano = "contra123"

# 3. Generar el hash (Esto es lo que guardas en la BD)
hash_generado = ph.hash(password_plano)

print("--- DATOS PARA TU BASE DE DATOS ---")
print(f"Contraseña original: {password_plano}")
print(f"Hash a guardar (Argon2): {hash_generado}")
print(f"Longitud del hash: {len(hash_generado)} caracteres")

# 4. (Opcional) Prueba de verificación para asegurar que funciona
try:
    ph.verify(hash_generado, password_plano)
    print("\n[OK] La verificación funciona correctamente.")
except:
    print("\n[X] Error en la verificación.")