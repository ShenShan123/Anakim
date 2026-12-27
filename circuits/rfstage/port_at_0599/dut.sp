* Analog Circuits SKY130, analogtobi_0599. See docs/source-audit.md.
.subckt port_at_0599 ib1 ib2 vcont1 vcont2 vcont3 vcont4 vdd vin1 vin2 vout1 vout2 vss
R1 vout1 vss 10k
R2 vout2 vss 10k
R3 ib1 n12 10k
R4 n13 ib2 10k
R5 ib1 n14 10k
R6 n15 ib2 10k
R7 ib1 n16 10k
R8 n17 ib2 10k
R9 n18 ib2 10k
R10 ib1 n19 10k
${prefix}11 n13 vcont1 n12 vdd ${pmos} ${width}
${prefix}12 n15 vcont2 n14 vdd ${pmos} ${mir}
${prefix}13 n17 vcont3 n16 vdd ${pmos} ${mir}
${prefix}14 n18 vcont4 n19 vdd ${pmos} ${mir}
${prefix}15 vout2 vin2 ib2 ib2 ${pmos} ${mir}
${prefix}16 vout1 vin1 ib1 ib1 ${pmos} ${mir}
.ends port_at_0599
