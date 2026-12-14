
### Init the docker 
docker-compose build
docker-compose up 

### Delete the database and shut down the containers
docker-compose down -v

### backend
docker exec -ti darky-backend /bin/sh
go build ./cmd/server
./server
##### puede que les pida que descaguen modulos o algo no se

### frontend
docker exec -ti darky-frontend /bin/sh
npm i --save-dev
npm run dev

### mysql
docker exec -ti user-db /bin/sh
mysql -u darky -ppass

### mongodb
docker exec -ti content-db /bin/sh
##### no me acuerdo
mongosh -

