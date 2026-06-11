--CIS-11-FInal-Project-Test-Calculator

File Name: TESTCALC.asm

Development Team: Calc is short for Calculator

Team Members: Irving Gonzalez, Augustin Taupin, and David Morales

--Project Overview

The Test Calculator application is a simplistic, low-level utility designed to integrate directly into existing educational platforms. Developed in LC-3 Assembly Language, it delivers essential course grade projections with minimal resource costs. This tool empowers students within universities and other educational institutions to quickly predict, plan, and analyze their academic performance, actively encouraging student success.

--Business Rationale

Ensuring student retention and supporting immediate performance tracking are primary goals of modern educational institutions. Delayed grade clarity risks impacting student academic planning, while immediate deployment optimizes study allocations where they matter most. The architecture is structured intentionally for straightforward packaging as an open source library module in the future.
System Architecture and User Workflow

The application abstracts hardware complexities into an automated workflow, processing inputs immediately upon collection. The user starts the program, the console requests five scores sequentially, the LC-3 hardware processes the data using pointers, the stack, and base-10 math, and the final results are displayed on the console.
User Roles and Execution Tasks

   * Launch the program by loading TESTCALC.asm within an LC-3 simulator environment.

   *Enter five sequential test scores constrained strictly between 0 and 100 when prompted by the system, hitting ENTER after each.

   * Observe the immediate console rendering of performance limits, averages, and institutional letter marks.

--Low-Level Technical Requirements Matrix

This application achieves structural efficiency through standard assembly-level principles:

  Pointer Logic: Iterates across memory locations dynamically using a shared sliding pointer variable (SPTR) targeting the SCORES array buffer.

  Iteration and Control Branching: Utilizes conditional loops tied directly to static counters (CNT) alongside two's complement additive transformations (NOT followed by ADD #1) to isolate maximum and minimum bounds.

  LIFO Stack Operations: Maps systemic isolation boundaries by initializing the stack pointer R6 at data anchor point BASE (xFE00). Every individual subroutine leverages save and restore routines to prevent register corruption.

  Base-10 Multi-Digit Processing: Parses continuous keyboard numeric inputs in GETSCORE using sequential iterative multiplications to process dynamic units places. It also deconstructs multi-digit output integers in PRINTNUM via structural base-10 divisions to render ASCII layouts cleanly to the user display window.

Grading and Metrics Specifications

The system tracks computations precisely against standard institutional metrics:

  90 to 100: A (Evaluated via Two's Complement using PG_N90)

  80 to 89: B (Evaluated via Two's Complement using PG_N80)

  70 to 79: C (Evaluated via Two's Complement using PG_N70)

   60 to 69: D (Evaluated via Two's Complement using PG_N60)

   0 to 59: F (Default fallback execution point)

Subroutine Reference Specifications
GETSCORE

   Input: None

   Output: R0 (Integer value)

   Description: Listens for keyboard inputs, prints character reflections, evaluates string terminations, and accumulates numerical equivalents. It handles stack save and restore operations for registers R1, R2, R3, and R7.

DIV

   Input: R2 (Divisor), R3 (Dividend)

   Output: R4 (Quotient), R5 (Remainder)

   Description: Performs manual algorithmic baseline integer division over target values using repetitive subtraction schemes. Context preservation is managed via local memory allocations SAVE1 and SAVE2.

PRINTNUM

   Input: R3 (Target value)

   Output: None

   Description: Splits multi-digit values into standalone single digits, adjusts for text offsets, and displays them cleanly using inline factor-10 reductions and an internal LIFO digit-reversing stack routine.

PRINTGRADE (PG)

   Input: None (Reads AVG variable directly from memory)

   Output: None

   Description: Conditional multi-stage branching checkpoints combined with system trap handlers to print alphanumeric grades.
