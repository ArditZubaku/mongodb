DOCKER_EXEC := docker compose exec -T mongodb
DB_CONNECT  := $(DOCKER_EXEC) mongosh "mongodb://localhost:27017" -u rootuser -p rootpass
DB_CONNECT_ATLAS := $(DOCKER_EXEC) mongosh "mongodb+srv://test-cluster.f5g7tym.mongodb.net/arditDB" --apiVersion 1 --username zubakuardit_db_user --password tcB1qecwjW3ulYpf
EVAL := $(DB_CONNECT) --eval
# hello is a built‑in function (db.hello()), introduced as part of the MongoDB server handshake and command API (replacing isMaster).
# COLLECTION := hello
COLLECTION := myCollection
DB := learning

up:
	docker compose up --build

up-d:
	docker compose up --build -d

down:
	docker compose down --remove-orphans

down-v:
	docker compose down -v

container-exec:
	docker exec -it mongodb bash

# mongosh is a JavaScript shell
# mongosh embeds a JavaScript engine (Node.js–based)
# Everything you type is parsed and executed as JavaScript
# MongoDB exposes database operations as JS objects and functions
db-connect:
	$(DOCKER_EXEC) mongosh mongodb://localhost:27017 -u rootuser -p rootpass

atlas-connect:
	$(DOCKER_EXEC) mongosh "mongodb+srv://test-cluster.f5g7tym.mongodb.net/" --apiVersion 1 --username zubakuardit_db_user --password tcB1qecwjW3ulYpf

show-dbs:
	 $(DB_CONNECT) --eval "show dbs;"

which-db:
	$(EVAL) "db;"

create-db:
	# `use` command will create or switch to a db if it exists
	# it won't be shown unless it has a document inside
	$(EVAL) "use $(DB);"

db-getName:
	$(EVAL) "db.getName();"

create-collection:
	$(EVAL) 'db.createCollection("$(COLLECTION)");'

create-collection-with-config:
	$(EVAL) 'db.createCollection("$(COLLECTION)", { capped: true, size: 6142800, max: 3000 });'

delete-collection:
	# This works too and actually I would prefer this
	# $(EVAL) 'db.getCollection("$(COLLECTION)").drop();'
	$(EVAL) 'db.$(COLLECTION).drop();'

drop-db:
	$(EVAL) "db.dropDatabase();"

show-help:
	$(EVAL) "db.help();"

# Mongo stores docs (rows) in collections (tables)
show-collections:
	$(EVAL) "show collections;"

show-collection-stats:
	$(EVAL) "db.$(COLLECTION).stats();"

# Mongo stores records as BSON docs - Binary JSON docs
STUDENT_DOC := { name: "Ardit Zubaku", studentId: "S123456", age: 22, major: "Computer Science", year: "Senior", gpa: 3.8, courses: ["Databases","Operating Systems","Web Development"], enrolled: true, createdAt: new Date() }

# if we try to add a doc to a collection that doesn't exist yet
# it will create the collection along the way
add-doc-to-collection:
	# DeprecationWarning: Collection.insert() is deprecated. Use insertOne, insertMany, or bulkWrite.	
	# $(EVAL)	'db.$(COLLECTION).insert($(STUDENT_DOC))'
	$(EVAL)	'db.$(COLLECTION).insertOne($(STUDENT_DOC));'
	$(DB_CONNECT) < student.js

add-many-docs-to-collection:
	$(DB_CONNECT) < students.js

add-many-docs-to-collection-atlas:
	$(DB_CONNECT_ATLAS) < students.js

collections-count:
	$(EVAL) 'db.$(COLLECTION).countDocuments();'

get-all:
	$(EVAL) "db.$(COLLECTION).find();"

get-all-pretty:
	$(EVAL) "db.$(COLLECTION).find().pretty();"

# if we don't declare the _id, mongo will assign one

get-male-students:
	$(EVAL) "db.$(COLLECTION).find({ gender: 'male' });"

get-male-students-specific-fields:
	$(EVAL) "db.$(COLLECTION).find({ gender: 'male' }, { _id: 1, name: 1, email: 1, age: 1 });"

get-male-students-exclude-fields:
	$(EVAL) "db.$(COLLECTION).find({ gender: 'male' }, { _id: 1, name: 0, email: 0, age: 0 });"

# NOTE: \$ is added to make it work with the Makefile, the Mongo command is just $eq
get-students-age-18:
	$(EVAL) "db.$(COLLECTION).find({ age: {\$$eq: 18 } });"

get-students-age-18-count:
	$(EVAL) "db.$(COLLECTION).find({ age: {\$$eq: 18 } }).count();"

get-students-age-not-18:
	$(EVAL) "db.$(COLLECTION).find({ age: {\$$ne: 18 } });"

get-students-age-18-plus:
	$(EVAL) "db.$(COLLECTION).find({ age: {\$$gt: 18 } });"

get-students-age-less-18:
	$(EVAL) "db.$(COLLECTION).find({ age: {\$$lt: 18 } });"

get-students-math:
	# Get all students that study math
	$(EVAL) "db.$(COLLECTION).find({ courses: { \$$all: ['Math'] } }, { courses: 1 });"

get-students-in-math:
	# Get all students that study math
	$(EVAL) "db.$(COLLECTION).find({ courses: { \$$in: ['Math'] } }, { courses: 1 });"

get-students-not-in-math:
	# Get all students that don't study math
	$(EVAL) "db.$(COLLECTION).find({ courses: { \$$nin: ['Math'] } }, { courses: 1 });"

update-student:
	$(EVAL) "db.$(COLLECTION).updateOne({ _id: ObjectId('69fae0330dc36262fd44ba90') }, { \$$set: { grade: 'B' } });"

update-student-delete-grade:
	$(EVAL) "db.$(COLLECTION).updateOne({ _id: ObjectId('69fae0330dc36262fd44ba90') }, { \$$unset: { gpa: 1 } });"

update-student-inc-age:
	# inc age for 3
	$(EVAL) "db.$(COLLECTION).updateOne({ _id: ObjectId('69fae0330dc36262fd44ba90') }, { \$$inc: { age: 3 } });"

update-student-remove-course:
	# remove one of its courses from the array
	$(EVAL) "db.$(COLLECTION).updateOne({ _id: ObjectId('69fae0330dc36262fd44ba90') }, { \$$pull: { courses: 'Art' } });"

update-student-add-course:
	# remove one of its courses from the array
	$(EVAL) "db.$(COLLECTION).updateOne({ _id: ObjectId('69fae0330dc36262fd44ba90') }, { \$$push: { courses: 'CS' } });"

get-student:
	$(EVAL) "db.$(COLLECTION).findOne({ _id: ObjectId('69fae0330dc36262fd44ba90') }, { grade: 1, gpa: 1, age: 1, courses: 1 });"

delete-student:
	$(EVAL) "db.$(COLLECTION).deleteOne({ _id: ObjectId('69fae0330dc36262fd44ba90') });"

delete-students-less-18:
	$(EVAL) "db.$(COLLECTION).deleteMany({ age: { \$$lt: 18 } });"

get-limit-5:
	$(EVAL) "db.$(COLLECTION).find().limit(5);"

get-limit-5-skip-1:
	$(EVAL) "db.$(COLLECTION).find().limit(5).skip(1);"

get-limit-5-sorted:
	# age asc
	$(EVAL) "db.$(COLLECTION).find().limit(5).sort({ age: 1 });"

forEach:
	$(EVAL) "db.$(COLLECTION).find().forEach((student)=>print(student._id));"

# nested objects are considered embedded
create-collection-with-validation:
	$(DB_CONNECT) < schema-validation.js

add-invalid-doc:
	$(EVAL) 'db.students_with_validation.insertOne({ name: 123 });'

analyse-query:
	$(EVAL) "db.$(COLLECTION).find().explain('executionStats');"

get-indexes:
	$(EVAL) "db.$(COLLECTION).getIndexes();"

create-index:
	$(EVAL) "db.$(COLLECTION).createIndex({ firstName: 1 });"

drop-index:
	$(EVAL) "db.$(COLLECTION).createIndex({ firstName: 1 });"

dump:
	# this dumps the data into /dump/database
	$(DOCKER_EXEC) bash -c "cd /data/db && mongodump -u rootuser -p rootpass --out /dump/$(DB);"

restore:
	$(DOCKER_EXEC) bash -c "mongorestore /dump/$(DB) -u rootuser -p rootpass;"

