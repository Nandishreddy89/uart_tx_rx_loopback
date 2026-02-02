# UART TX-RX Loopback System (Verilog)

This project implements a complete UART Transmitter and Receiver with loopback functionality using Verilog HDL.

## Features
- Baud rate generator (9600 bps)
- FSM-based UART transmitter
- UART receiver with center sampling
- TX-RX loopback verification

## Tools Used
- Verilog HDL
- Icarus Verilog
- GTKWave
- VS Code

## How to Run

iverilog -o uart_sim src/*.v tb/tb_loopback.v  
vvp uart_sim  
gtkwave dump.vcd

## Author
Nandish Reddy
