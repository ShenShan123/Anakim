* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0754 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
Q1 n11 n11 n32 external_pnp
Q2 n11 n11 n31 external_pnp
Q3 n10 vb1 n29 external_pnp
Q4 n12 vb1 n28 external_pnp
Q5 n16 vb2 n21 external_npn
Q6 n18 n15 n17 external_npn
Q7 n17 n17 n23 external_npn
Q8 n15 n17 n22 external_npn
Q9 n13 vb2 n24 external_npn
Q10 n11 vb2 n25 external_npn
Q11 n35 vb2 n26 external_npn
Q12 vdd n34 n35 external_npn
Q13 vdd vin1 n13 external_npn
Q14 n12 n13 n30 external_npn
Q15 n10 n35 n33 external_npn
Q16 vdd vb1 n27 external_npn
R17 vout1 vss 10k
R18 n21 vss 10k
R19 vdd n28 10k
R20 vdd n29 10k
R21 n20 vss 10k
R22 n20 vss 10k
R23 n14 vss 10k
R24 n14 vss 10k
R25 n9 vss 10k
R26 n23 n20 10k
R27 n22 n14 10k
R28 n24 n9 10k
R29 n25 n9 10k
R30 n26 n9 10k
R31 n30 n31 10k
R32 n33 n32 10k
${prefix}33 n16 n16 n27 vdd ${pmos} ${mir}
${prefix}34 n18 n16 n10 vdd ${pmos} ${mir}
${prefix}35 n15 n16 n12 vdd ${pmos} ${mir}
${prefix}36 vout1 vclk1 n34 vss ${nmos} ${width}
${prefix}37 vdd n19 vout1 vss ${nmos} ${width}
${prefix}38 n19 vclk1 n18 vss ${nmos} ${width}
${prefix}39 n18 vclk2 n34 vss ${nmos} ${width}
C40 n19 vss 1p
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_0754
