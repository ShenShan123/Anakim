* Analog Circuits SKY130, analogtobi_0763. See docs/source-audit.md.
.subckt gap_at_0763 ib1 ib2 ib3 vclk1 vclk2 vdd vin1 vout1 vss
Q1 vout1 ib1 vdd external_pnp
Q2 vss n15 n18 external_pnp
Q3 ib1 n18 vdd external_pnp
Q4 vss n16 n15 external_pnp
Q5 vss n16 n16 external_pnp
Q6 ib2 vclk1 n12 external_pnp
Q7 ib2 vclk2 n11 external_pnp
${prefix}8 n15 n14 n17 vdd ${pmos} ${width}
${prefix}9 n16 ib1 n17 vdd ${pmos} ${mir}
${prefix}10 n18 ib3 n20 vdd ${pmos} ${mir}
${prefix}11 n20 n13 vdd vdd ${pmos} ${mir}
${prefix}12 n21 n13 vdd vdd ${pmos} ${mir}
${prefix}13 n17 ib3 n21 vdd ${pmos} ${mir}
${prefix}14 n12 ib3 n22 vdd ${pmos} ${mir}
${prefix}15 n22 n13 vdd vdd ${pmos} ${mir}
${prefix}16 n24 n13 vdd vdd ${pmos} ${mir}
${prefix}17 n11 ib3 n24 vdd ${pmos} ${mir}
${prefix}18 ib3 ib3 n13 vdd ${pmos} ${mir}
${prefix}19 n13 n13 vdd vdd ${pmos} ${mir}
D20 n19 n11 external_d
.model external_d D is=1e-14 n=1 rs=1
D21 n12 n23 external_d
D22 n14 n12 external_d
D23 vin1 n12 external_d
D24 n11 n14 external_d
D25 n11 vin1 external_d
C26 n18 n15 1p
C27 n14 vss 1p
R28 vout1 vss 10k
R29 n19 ib1 10k
R30 n23 ib1 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends gap_at_0763
