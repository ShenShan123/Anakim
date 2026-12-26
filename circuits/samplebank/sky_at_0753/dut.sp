* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0753 vb1 vb2 vclk1 vdd vin1 vout1 vss
Q1 n16 vb2 vdd external_pnp
Q2 n30 n30 n21 external_pnp
Q3 n31 vb2 n24 external_pnp
Q4 n30 n30 n25 external_pnp
Q5 n22 vb2 n27 external_pnp
R6 vout1 vss 10k
R7 n15 vss 10k
R8 n17 vss 10k
R9 n29 vss 10k
R10 n18 vss 10k
R11 n19 n29 10k
R12 n20 n29 10k
R13 n23 n21 10k
R14 vdd n24 10k
R15 n28 n29 10k
R16 n26 n25 10k
R17 vdd n27 10k
Q18 n14 n9 n11 external_npn
Q19 n11 n11 n15 external_npn
Q20 n9 n11 n17 external_npn
Q21 n10 vb1 n18 external_npn
Q22 n30 vb1 n19 external_npn
Q23 n13 vb1 n20 external_npn
Q24 vdd vin1 n13 external_npn
Q25 n31 n13 n23 external_npn
Q26 n12 vb1 n28 external_npn
Q27 vdd vout1 n12 external_npn
Q28 n22 n12 n26 external_npn
${prefix}29 n14 n10 n22 vdd ${pmos} ${mir}
${prefix}30 n10 n10 n16 vdd ${pmos} ${mir}
${prefix}31 n9 n10 n31 vdd ${pmos} ${mir}
${prefix}32 vdd n8 vout1 vss ${nmos} ${width}
${prefix}33 n8 vclk1 n14 vss ${nmos} ${width}
C34 n8 vss 1p
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_0753
