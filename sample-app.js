import { MongoClient, ServerApiVersion } from 'mongodb';
const uri = "mongodb+srv://zubakuardit_db_user:tcB1qecwjW3ulYpf@test-cluster.f5g7tym.mongodb.net/?appName=test-cluster";

// Create a MongoClient with a MongoClientOptions object to set the Stable API version
const client = new MongoClient(
  uri,
  {
    serverApi: {
      version: ServerApiVersion.v1,
      strict: true,
      deprecationErrors: true,
    }
  },
);

async function run() {
  try {
    // Connect the client to the server	(optional starting in v4.7)
    await client.connect();
    // Send a ping to confirm a successful connection
    await client.db("admin").command({ ping: 1 });
    console.log("Pinged the deployment. You successfully connected to MongoDB!");

    const collection = client.db("arditDB").collection("student");
    const data = await collection.findOne({ age: { $eq: 18 } })
    console.dir(data)
  } finally {
    // Ensures that the client will close when you finish/error
    await client.close();
  }
}
run().catch(console.dir);

