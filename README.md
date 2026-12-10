# Formal Verification of a Pipelined Stack (FPV)

**Poojith Pogarthi | ECE 506 — Fall 2026 | Portland State University**

## Project Overview

In this project, I investigated the functional correctness of an existing pipelined stack design using simulation and Formal Property Verification (FPV). My objective was to establish a measurable verification baseline, identify functional RTL defects, correct the design, and improve formal proof convergence without replacing the original architecture.

I developed a self-checking SystemVerilog testbench, SystemVerilog Assertions (SVA), an independent stack reference model, and a symbolic data-tracking model. I used QuestaSim for simulation and Cadence JasperGold for formal verification, counterexample analysis, and coverage measurement.

I identified and corrected two RTL defects involving FSM transitions and pipelined data handling. After the corrections and the introduction of symbolic abstraction and inductive invariants, I achieved **52/52 fully proven assertions, 67/67 reachable cover obligations, 100% cone-of-influence coverage, and 100% reported proof-core coverage** in the final symbolic verification environment. The corrected design also passed all 3,108 simulation checks.

## 1\. Design Under Verification

I selected the existing [Stack Unit (Type 2)](https://github.com/drom/stack/tree/master/stack2) as the design under verification (DUV). I preserved its pipelined architecture and maintained separate copies of the original and corrected RTL to support baseline comparison.

|Design characteristic|Configuration|
|-|-|
|Top-level module|`stack2`|
|Data width|16 bits|
|Address width|8 bits|
|Physical memory|256 × 16-bit, single port|
|Memory read latency|Two cycles|
|Controller|Four-state, one-hot FSM|
|Reset|Active-low asynchronous reset|
|Verified logical depth|1–64 entries|

The design uses three data registers (`s0`, `s1`, `s2`), read and write pointers (`spr`, `spw`), and a pipelined memory interface. The externally visible register `s0` represents the top of the stack. The FSM coordinates register updates and memory refills during consecutive and mixed stack operations.

### Supported commands

|Opcode|Command|Logical behavior|
|-|-|-|
|`000`|NOP|Preserve the stack|
|`001`|DROP|Remove the top entry|
|`010`|DUP|Duplicate the current top entry|
|`100`|UP|Replace the top entry with input data|
|`101`|DROP-UP|Remove the top entry and replace the new top with input data|
|`110`|DUP-UP|Append input data as the new top entry|

I restricted verification to the six documented commands. Opcodes `011` and `111` remain outside the verification scope and were not implemented as new operations.

## 2\. Verification Objectives and Scope

I established the following objectives:

* Verify reset behavior, legal FSM transitions, pointer updates, and memory-interface control.
* Verify stack data integrity and last-in, first-out (LIFO) behavior across legal command sequences.
* Exercise all six commands, all four FSM states, consecutive operations, and mixed push/pop sequences.
* Identify RTL defects using simulation mismatches and formal counterexamples, then evaluate the corrected RTL.
* Improve proof convergence through symbolic abstraction and proven inductive invariants.
* Measure simulation coverage, formal reachability, cone-of-influence (COI) coverage, and proof-core coverage.

I modeled reset as establishing one logical zero-valued entry. I constrained the environment to prevent operations below logical depth 1 or above logical depth 64. These are verification assumptions, not hardware-enforced full/empty flags. I retained the physical memory in the final formal model rather than black-boxing it.

## 3\. Verification Methodology

I followed an incremental verification flow:

```text
Original RTL
    |
    +-- Self-checking simulation and coverage baseline
    |
    +-- Structural SVA and formal coverage baseline
    |
    +-- Independent reference-model verification
    |
    +-- Counterexample analysis and two RTL corrections
    |
    +-- Corrected simulation and formal regression
    |
    +-- Symbolic data tracking and inductive invariants
    |
    +-- Final proof closure and coverage measurement
```

### 3.1 Simulation-based verification

I developed a queue-based, self-checking SystemVerilog testbench that maintains an independent logical stack and compares the expected top value with the DUT output after each operation.

I combined directed scenarios with 2,000 randomized legal operations using seed `506`. The directed scenarios included individual commands, consecutive pushes and pops, mixed pipeline operations, repeated address reuse, and reset during intermediate FSM states.

I collected 64 functional coverage bins: six command bins, four state bins, three operation-class bins, three depth-range bins, 36 command-pair bins, and 12 state/operation-class cross bins. I also collected statement, branch, condition, expression, and toggle coverage.

I used the same testbench, seed, and simulation coverage configuration for the original and corrected RTL, enabling a direct comparison of observed functional behavior.

### 3.2 Baseline formal verification

I developed 40 structural and behavioral assertions and 25 explicit cover properties. I used SystemVerilog `bind` to attach the verification logic without embedding assertions in the original RTL.

The properties checked reset initialization, one-hot state encoding, all 12 state/operation-class transition cases, pointer arithmetic, register updates, and memory enable/address selection. The baseline run proved 39 assertions and exposed one failing FSM transition assertion.

### 3.3 Independent reference-model verification

I extended the formal environment with a 64-entry logical stack model that implements the six command semantics independently of the DUT's internal FSM, registers, and memory pipeline.

This extension added eight assertions and four explicit cover properties. It enabled end-to-end comparisons between the DUT output and the expected logical top of the stack, revealing functional failures that local structural checks alone did not expose.

### 3.4 Symbolic abstraction and proof convergence

After correcting the RTL, I encountered proof timeouts with the full-array reference model. Increasing proof time limits, trying alternative engines, and introducing individual data lemmas did not resolve all remaining properties.

I therefore developed a symbolic model that tracks one arbitrary, time-invariant logical index and its associated 16-bit data value. Instead of maintaining a second full stack array, I tracked the logical depth and updated the selected entry according to the command semantics.

I introduced nine supporting lemmas covering depth consistency, pointer relationships, valid register contents, memory-pipeline data, and the backing memory. I combined the state-dependent data relationships into a single inductive invariant and proved it before reusing proven properties to discharge the individual obligations.

The final symbolic environment contains 40 structural assertions, two symbolic-model assertions, nine supporting lemmas, and one combined invariant. Its 67 cover obligations include 27 explicitly authored covers and 40 automatically generated precondition covers.

For `DUP`, the symbolic tracker copies the DUT's current top value. The functional argument therefore relies on the proven top property for every arbitrary constant index and induction over the operation history: reset establishes the initial value, each non-DUP operation preserves the corresponding logical semantics, and a DUP copies the correct logical top provided correctness holds up to that cycle. I distinguish this reasoning from an independently completed automated array-equivalence proof.

## 4\. RTL Defects Identified and Corrected

### Bug 1 — Incorrect FSM transition on push in state B

I identified a mismatch between the documented state transition and the implemented RTL through the failing `ast\_B\_push` assertion. A push in state B incorrectly transitioned to state D rather than state A, causing incorrect pipeline-state handling.

```systemverilog
// Original
7'b??10\_?10: state\_nxt = 4'b1000;

// Corrected
7'b??10\_?10: state\_nxt = 4'b0001;
```

I corrected the next-state assignment and verified that the FSM transition assertion passed. However, independent reference-model verification still exposed a data-integrity failure.

### Bug 2 — Stale register data on push in state D

I analyzed the remaining reference-model counterexample and traced the failure to the update of `s2` during a push in state D. In this state, the relevant second logical stack entry is available through the memory output `q`, rather than the stale value in `s1`.

```systemverilog
// Original
s2 <= cmd\[1] ? s1 : q;

// Corrected
s2 <= cmd\[1] ? (state\[3] ? q : s1) : q;
```

I modified the data selection to use the correct source in state D and updated the corresponding structural assertion to reflect the corrected behavior. I retained the independent simulation checker and command semantics. The memory module was unchanged.

## 5\. Verification Results

### Simulation regression

|Metric|Original RTL|Corrected RTL|
|-|-:|-:|
|Total checks|3,108|3,108|
|Passed checks|2,966|3,108|
|Mismatches|142|0|
|Check pass rate|95.43%|100%|
|Functional coverage|100%|100%|
|Code coverage|99.77%|99.77%|
|Regression result|FAIL|PASS|

I eliminated all observed simulation mismatches while retaining the same stimulus and coverage configuration. The original 142 mismatches represent failing checks, not 142 independent RTL defects. The remaining code coverage gap is associated with upper write-pointer toggle bits outside the selected logical depth range.

### Formal verification progression

|Verification stage|Assertions|Proven|Failed|Undetermined|Covers reached|
|-|-:|-:|-:|-:|-:|
|Original RTL — structural baseline|40|39|1|0|64/64|
|Original RTL — independent reference model|48|43|5|0|74/74|
|RTL after first correction|48|44|4|0|74/74|
|RTL after both corrections — array model|48|44|0|4|74/74|
|RTL after both corrections — symbolic model|52|52|0|0|67/67|

The five failing assertions in the enhanced original-RTL environment are not five independent defects. The final symbolic run achieved unbounded proof for all 52 assertions, with no bounded-only or manually marked proofs. The maximum verified logical depth of 64 was reached by a cover witness at 66 cycles.

### Formal coverage

|Metric|Structural baseline|Final symbolic environment|
|-|-:|-:|
|DUT COI coverage|100% (255/255)|100% (257/257)|
|DUT reported proof-core coverage|74.12% (189/255)|100% (257/257)|
|Memory reported proof-core coverage|0% (0/66)|100% (66/66)|

I observed an increase of 25.88 percentage points in reported DUT proof-core coverage. COI coverage was already complete at baseline, demonstrating that structural relevance alone does not establish functional correctness. The baseline proof-core measurement timed out, whereas the final measurement completed for all modeled coverage items. The corrected RTL also introduced two additional coverage items, and the property sets and proof strategies differ. I therefore report this as a progression of measured results, not a strictly controlled comparison of proof-core effectiveness.

## 6\. Repository Organization

```text
ECE\_506\_Stack\_FPV/
├── rtl/                 # Original stack and memory RTL
├── rtl\_corrected/       # Corrected stack and unchanged memory RTL
├── sim/                 # Self-checking testbench and simulation scripts
├── formal/              # Assumptions, assertions, models and proof scripts
├── docs/                # Original design documentation
├── reports/             # Locally generated verification evidence
├── .gitignore
└── README.md
```

### Key verification files

|File|Purpose|
|-|-|
|`sim/stack\_tb.sv`|Independent queue-based simulation checker and coverage|
|`sim/run\_sim.do`|Original RTL simulation|
|`sim/run\_sim\_corrected.do`|Corrected RTL simulation and coverage|
|`formal/stack\_assumptions.sv`|Legal commands and logical depth constraints|
|`formal/stack\_baseline\_sva.sv`|Original structural assertion and cover suite|
|`formal/stack\_corrected\_sva.sv`|Structural suite for corrected RTL|
|`formal/stack\_reference\_model.sv`|Independent full-array reference model|
|`formal/stack\_symbolic\_model.sv`|Arbitrary-index symbolic data tracker|
|`formal/stack\_symbolic\_lemmas.tcl`|Register, pipeline, depth and pointer invariants|
|`formal/stack\_symbolic\_memory.tcl`|Symbolic backing-memory invariant|
|`formal/stack\_combined\_invariant.tcl`|Combined inductive data invariant|
|`formal/run\_symbolic\_final.tcl`|Final staged proof and coverage flow|

I retained the intermediate proof scripts to document the development of the verification strategy, including unsuccessful convergence and equivalence experiments. Generated databases, raw tool logs, and tool screenshots are excluded from version control and retained locally, subject to applicable software-license restrictions.

## 7\. Execution Instructions

### Tools and prerequisites

I executed the project using QuestaSim 2024.2 and Cadence JasperGold 2024.06p002 in a licensed Linux EDA environment. The corresponding tools must be available in the shell environment before running the scripts.

The commands below assume the repository root as the starting directory. The existing formal TCL scripts retain absolute output paths from my original execution environment; running them elsewhere requires adjusting those output paths. The archived scripts are otherwise preserved as used in the project.

### Simulation

```bash
cd sim
vsim -do run\_sim.do
```

For the corrected RTL, start a separate simulation session from `sim/`:

```bash
vsim -do run\_sim\_corrected.do
```

The scripts compile the corresponding RTL, run the same self-checking testbench with seed `506`, and generate simulation coverage results. The original simulation script writes to `reports/simulation/`; the detailed baseline evidence was archived separately under `reports/simulation\_baseline/`.

### Formal verification

From the repository root, enter the formal directory:

```bash
cd formal
```

Run the desired verification stage in a separate JasperGold session:

```bash
# Structural baseline and formal coverage
jaspergold -fpv run\_baseline\_cov.tcl

# Original RTL with independent reference model
jaspergold -fpv run\_enhanced\_cov.tcl

# Corrected RTL with independent reference model
jaspergold -fpv run\_corrected\_cov.tcl

# Final symbolic verification and coverage
jaspergold -fpv run\_symbolic\_final.tcl
```

The final script initializes coverage, elaborates the corrected RTL, applies the environment assumptions, proves depth and pointer lemmas, proves the combined invariant, discharges the symbolic properties, and runs the remaining assertions and covers. It then exports FPV, COI, and proof-core reports and saves the coverage database locally. Use a fresh output directory or archive existing reports before repeating intermediate runs that do not overwrite existing files.

## 8\. Limitations and Future Work

I verified the default 16-bit data and 8-bit address configuration under the six supported commands and logical depth range of 1–64. I did not claim correctness for unsupported opcodes, arbitrary parameter configurations, or the full physical memory capacity.

Although the final symbolic environment achieved complete proof closure, four assertions in the original full-array model remained undetermined after the corrected-RTL proof runs. A separate automated data-equivalence experiment also timed out. These results indicate unresolved proof convergence, not a demonstrated functional failure. Future work could investigate a more scalable automated refinement proof, extend the verified depth, and perform mutation-based verification-quality analysis.

## 9\. Conclusion

Through this project, I demonstrated how simulation and formal verification complement one another in validating a pipelined hardware design. I used structural assertions to identify an FSM defect, independent reference-model checking to expose a deeper data-integrity defect, and counterexample-guided debugging to correct both issues.

I also learned that high simulation coverage and complete COI coverage do not necessarily imply functional correctness or proof closure. By applying symbolic abstraction and combined inductive invariants, I achieved full proof closure for the final symbolic property suite while preserving the original stack architecture and documenting the remaining limits of the array-based approach.

## References and Attribution

* Original RTL and design documentation: [drom/stack — Stack Unit (Type 2)](https://github.com/drom/stack/tree/master/stack2).
* Verification language: IEEE SystemVerilog and SystemVerilog Assertions (IEEE 1800).
* Verification tools: Siemens QuestaSim and Cadence JasperGold FPV.

The original stack architecture, RTL, and accompanying design documentation are attributed to the upstream project. My contributions are the verification environments, RTL corrections, proof-convergence methodology, execution scripts, and analysis of verification results. Upstream redistribution terms must be respected; this README does not grant a license to third-party RTL or proprietary EDA materials.



