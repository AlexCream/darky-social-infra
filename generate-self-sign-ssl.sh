#!/bin/bash
mkdir -p nginx/ssl

echo "Generating self-signed SSL certificate for development..."
echo ""

openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout nginx/ssl/key.pem \
  -out nginx/ssl/cert.pem \
  -subj "/C=US/ST=State/L=City/O=Organization/CN=localhost"

echo ""
echo "✓ SSL certificate generated successfully!"
echo ""
echo "Files created:"
echo "  - nginx/ssl/cert.pem (certificate)"
echo "  - nginx/ssl/key.pem (private key)"
echo ""
echo "⚠️  NOTE: This is a self-signed certificate for DEVELOPMENT only."
echo "   Browsers will show a security warning. For production, use:"
echo "   - Let's Encrypt (certbot)"
echo "   - A commercial SSL certificate"
echo ""

# Set proper permissions
chmod 600 nginx/ssl/key.pem
chmod 644 nginx/ssl/cert.pem

echo "Done"
