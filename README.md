FPGA Day 7 – Bridge Repair !!

This project is my VHDL solution for Advent of Code Day 7 (Bridge Repair).
I implemented it based on the example input provided in the problem.

Each equation has a target value and a list of numbers.
Between the numbers I can only use + or *.
Operations are evaluated strictly left to right and the order of numbers cannot change.

For every equation, I simply try all possible combinations of + and *.
If any combination produces the target value, I count that equation as valid
and add its target value to the final sum.

For the given example input, the final result is 3749.

Files are : 
- day7_bridge_repair.vhd : main RTL logic
- tb_day7_bridge_repair.vhd : simple testbench

Simulation==>
Run the testbench in Vivado.
The simulation prints the final SUM and checks that the result is 3749.

