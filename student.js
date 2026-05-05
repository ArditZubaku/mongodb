db.getCollection("student").insertOne({
  name: "Ardit Zubaku",
  studentId: "S123456",
  age: 22,
  major: "Computer Science",
  year: "Senior",
  gpa: 3.8,
  courses: ["Databases", "Operating Systems", "Web Development"],
  enrolled: true,
  createdAt: new Date()
});
