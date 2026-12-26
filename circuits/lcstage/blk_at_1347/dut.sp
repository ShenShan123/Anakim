* Adapted from Analog Circuits SKY130. analogtobi_1347, core. See docs/blocks.md.
.subckt blk_at_1347 vb1 vb2 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n24 vref1 n17 vss ${nmos} ${width}
${prefix}2 vb1 n22 n17 vss ${nmos} ${width}
${prefix}3 n17 n14 vss vss ${nmos} ${width}
${prefix}4 n24 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n14 n14 vss vss ${nmos} ${width}
${prefix}7 n14 n15 vdd vdd ${pmos} ${mir}
R8 n15 vss 10k
${prefix}9 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}10 n21 n18 n13 n13 ${pmos} ${mir}
${prefix}11 n18 n18 n13 n13 ${pmos} ${mir}
${prefix}12 n20 n24 n13 n13 ${pmos} ${mir}
${prefix}13 n19 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}14 n16 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}15 n21 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}16 n13 vcont1 vin1 vin1 ${pmos} ${mir}
C17 vout1 vss 1p
C18 vout1 n23 1p
C19 n21 n16 1p
L20 n21 n19 1u
${prefix}21 n20 vb2 vss vss ${nmos} ${width}
${prefix}22 n18 n20 vss vss ${nmos} ${width}
${prefix}23 n20 n20 vss vss ${nmos} ${width}
${prefix}24 n19 vcont4 vss vss ${nmos} ${width}
R25 n22 vss 10k
R26 vout1 n22 10k
D27 n23 n16 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends blk_at_1347
