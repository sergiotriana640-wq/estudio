import express from "express"
import { engine } from "express-handlebars"
import { Server } from "socket.io"
import http from "http"

const app = express()
const server = http.createServer(app)
const io = new Server(server)

app.use(express.json())
app.use(express.urlencoded({ extended: true }))

app.engine("handlebars", engine())
app.set("view engine", "handlebars")

let products = [
{ id: 1, title: "Laptop", price: 1200 },
{ id: 2, title: "Mouse", price: 25 }
]

// HOME
app.get("/", (req, res) => {

let html = `
<html>
<body>

<h1>Lista de Productos</h1>

<ul>
${products.map(p => `<li>${p.title} - $${p.price}</li>`).join("")}
</ul>

<a href="/realtimeproducts">Ir a productos en tiempo real</a>

</body>
</html>
`

res.send(html)

})


// REALTIME PRODUCTS
app.get("/realtimeproducts", (req, res) => {

let html = `
<html>
<body>

<h1>Productos en Tiempo Real</h1>

<h3>Agregar producto</h3>

<input id="title" placeholder="Nombre">
<input id="price" placeholder="Precio">

<button onclick="addProduct()">Agregar</button>

<h3>Eliminar producto</h3>

<input id="deleteId" placeholder="ID producto">

<button onclick="deleteProduct()">Eliminar</button>

<hr>

<ul id="productList"></ul>

<script src="/socket.io/socket.io.js"></script>

<script>

const socket = io()

const productList = document.getElementById("productList")

socket.on("updateProducts", products => {

productList.innerHTML = ""

products.forEach(product => {

const li = document.createElement("li")

li.innerText = product.title + " - $" + product.price + " (ID: " + product.id + ")"

productList.appendChild(li)

})

})

function addProduct(){

const product = {
title: document.getElementById("title").value,
price: document.getElementById("price").value
}

socket.emit("addProduct", product)

}

function deleteProduct(){

const id = document.getElementById("deleteId").value

socket.emit("deleteProduct", id)

}

</script>

</body>
</html>
`

res.send(html)

})


// WEBSOCKET
io.on("connection", socket => {

console.log("Cliente conectado")

socket.emit("updateProducts", products)

socket.on("addProduct", product => {

product.id = Date.now()

products.push(product)

io.emit("updateProducts", products)

})

socket.on("deleteProduct", id => {

products = products.filter(p => p.id != id)

io.emit("updateProducts", products)

})

})

server.listen(8080, () => {

console.log("Servidor funcionando en http://localhost:8080")

})