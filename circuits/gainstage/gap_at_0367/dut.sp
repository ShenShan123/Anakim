* Analog Circuits SKY130, analogtobi_0367. See docs/source-audit.md.
.subckt gap_at_0367 ib1 ib2 vb1 vb2 vb3 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n14 vb1 n16 vss ${nmos} ${width}
${prefix}2 vout2 ib2 vss vss ${nmos} ${width}
${prefix}3 vout1 ib2 vss vss ${nmos} ${width}
${prefix}4 n16 vin1 ib1 vss ${nmos} ${width}
${prefix}5 n17 vin2 ib1 vss ${nmos} ${width}
${prefix}6 n13 vb1 n17 vss ${nmos} ${width}
${prefix}7 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}8 vout2 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n14 vb2 n20 n20 ${pmos} ${mir}
${prefix}10 n13 vb2 n19 n19 ${pmos} ${mir}
${prefix}11 n20 vb3 vdd vdd ${pmos} ${mir}
${prefix}12 n19 vb3 vdd vdd ${pmos} ${mir}
R13 n11 vout2 10k
R14 vout1 n12 10k
R15 ib2 vout2 10k
R16 vout1 ib2 10k
R17 n18 vout2 10k
R18 vout1 n15 10k
C19 n17 n11 1p
C20 n12 n16 1p
C21 n13 n18 1p
C22 n15 n14 1p
.ends gap_at_0367
