# FSM-based-Vending-Machine-Controller

## 📌 Overview

This project implements a Finite State Machine (FSM)–based vending machine controller designed using a modular Mealy FSM approach. The system cleanly separates product selection logic and money handling logic, making the design scalable, readable, and hardware-friendly. 
The controller follows the real-world vending flow : Select product → Insert money → Validate amount → Dispense product / Return change.

## 🎯 Project Objectives

* Design a clear and deterministic FSM for a vending machine
* Use Mealy machine modeling for efficient output generation
* Convert state diagram → Mealy state table → D flip-flop equations
* Ensure correctness, scalability, and ease of hardware implementation

## 🧠 System Architecture

The system is divided into two interacting FSMs and then called through a main function

### 1️⃣ Product Selection FSM

* Handles product selection (Currently only 3 products supported)
* Maps selected product to its cost (Product A, B, C cost Rs 5, Rs 10, Rs 20 respectively)
* Outputs selected product ID and required cost

### 2️⃣ Money Handling FSM

* Handles coin/money input and accumulated balance
* Includes a return state if inserted money is less than required
* Handles exact and excess payment
* Outputs dispense signal and return/change signal

## 🔁 FSM Modeling Approach

* Mealy machine is used where outputs depend on current state and input
* Faster response compared to Moore FSM
* Clearly defined state encoding and safe transitions for all inputs

## 📊 Design Flow

1. Define functional requirements
2. Draw state diagrams for each FSM
3. Convert diagrams to Mealy state tables
4. Encode states using D flip-flops
5. Derive next-state and output equations
6. Verify correctness and completeness

## 🧩 Key Features

* Modular FSM design
* Scalable to multiple products
* Clear separation of concerns
* Hardware-implementable logic
* Suitable for coursework, FPGA/ASIC FSM practice and embedded systems fundamentals

## 🛠 Tools & Concepts Used

* Finite State Machines (FSM)
* Mealy model
* State encoding
* D Flip-Flop–based implementation
* Digital logic design principles
* Verilog
* Xilinx Vivado

## 📂 Repository Structure

```
├── state_diagrams/
│   ├── product_fsm.png
│   └── money_fsm.png
├── state_tables/
│   ├── product_fsm_table.md
│   └── money_fsm_table.md
├── equations/
│   └── dff_equations.md
├── simulation/
└── README.md
```

## 🚀 Possible Future Improvements

* Support multiple coin denominations.
* Expand it to more than 3 products.

## 📚 Learning Outcomes

* Practical FSM design methodology
* Real-world control logic modeling
* Transition from concept → table → hardware equations
* Strong foundation in digital systems and embedded design

## 🤝 Communications

Contributions, suggestions and improvements are welcome. Feel free to also point out any issue / mistake if found.

## 📜 License

This project is open-source and intended for educational use.
