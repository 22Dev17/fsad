myinventory.js
const express = require("express");
const cors = require("cors");

const app = express();
app.use(cors());          // allow requests from React
app.use(express.json());  // read JSON from the request body

const inventory = [
  { id: 1, prodname: "prod1", qty: 12, price: 12 },
  { id: 2, prodname: "prod2", qty: 1, price: 13 },
  { id: 3, prodname: "prod3", qty: 10, price: 14 },
  { id: 4, prodname: "prod4", qty: 19, price: 16 },
];

// Send all products
app.get("/", (req, res) => {
  res.json(inventory);
});

// Add a product
app.post("/add", (req, res) => {
  const invent = {
    id: req.body.id,
    prodname: req.body.prodname,
    qty: req.body.qty,
    price: req.body.price,
  };
  inventory.push(invent);
  res.json(inventory);
});

app.listen(8000, () => {
  console.log("express is working at http://localhost:8000");
});

/////
import React, { useState, useEffect } from "react";
import ReactDOM from "react-dom/client";
import axios from "axios";

const styles = `
  body { font-family: Arial, sans-serif; margin: 40px; }
  h1 { color: darkblue; }
  table { border-collapse: collapse; margin-bottom: 20px; }
  th, td { border: 1px solid black; padding: 8px; text-align: left; }
  th { background-color: lightgray; }
  input, button { padding: 8px; margin-right: 8px; }
`;

// Shows the table
function Display_Inventory({ inventory }) {
  return (
    <div>
      <h1>Inventory Management</h1>
      <table>
        <thead>
          <tr>
            <th>ID</th>
            <th>Product Name</th>
            <th>Quantity</th>
            <th>Price</th>
          </tr>
        </thead>
        <tbody>
          {inventory.map((item) => (
            <tr key={item.id}>
              <td>{item.id}</td>
              <td>{item.prodname}</td>
              <td>{item.qty}</td>
              <td>{item.price}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

// Form to add a product
function AddInventory({ setInventory }) {
  const [id, setId] = useState("");
  const [prodname, setProdname] = useState("");
  const [qty, setQty] = useState("");
  const [price, setPrice] = useState("");

  const submitEvent = async (e) => {
    e.preventDefault();
    const product = {
      id: Number(id),
      prodname: prodname,
      qty: Number(qty),
      price: Number(price),
    };
    const response = await axios.post("http://localhost:8000/add", product);
    setInventory(response.data);
    setId("");
    setProdname("");
    setQty("");
    setPrice("");
  };

  return (
    <form onSubmit={submitEvent}>
      <h1>Add Product</h1>
      <input type="number" placeholder="ID" value={id} onChange={(e) => setId(e.target.value)} required />
      <input type="text" placeholder="Product Name" value={prodname} onChange={(e) => setProdname(e.target.value)} required />
      <input type="number" placeholder="Quantity" value={qty} onChange={(e) => setQty(e.target.value)} required />
      <input type="number" placeholder="Price" value={price} onChange={(e) => setPrice(e.target.value)} required />
      <button type="submit">Add</button>
    </form>
  );
}

// Parent: holds the inventory and loads it once
function App() {
  const [inventory, setInventory] = useState([]);

  useEffect(() => {
    axios
      .get("http://localhost:8000")
      .then((response) => setInventory(response.data))
      .catch(() => alert("Start the server first: node myinventory.js"));
  }, []);

  return (
    <div>
      <Display_Inventory inventory={inventory} />
      <AddInventory setInventory={setInventory} />
    </div>
  );
}

const root = ReactDOM.createRoot(document.getElementById("root"));
root.render(
  <React.StrictMode>
    <style>{styles}</style>
    <App />
  </React.StrictMode>
);
