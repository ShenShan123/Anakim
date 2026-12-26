* Adapted from Analog Circuits SKY130. analogtobi_0295, core. See docs/blocks.md.
.subckt blk_at_0295 ib1 vb1 vb2 vb3 vb4 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 vb1 n13 vss ${nmos} ${width}
${prefix}2 vout1 vb1 n15 vss ${nmos} ${width}
${prefix}3 n13 vb4 vss vss ${nmos} ${width}
${prefix}4 n15 vb4 vss vss ${nmos} ${width}
${prefix}5 n16 vin1 ib1 vss ${nmos} ${width}
${prefix}6 n14 vin2 ib1 vss ${nmos} ${width}
R7 vout1 vin1 10k
R8 vin2 vout2 10k
R9 vin2 n11 10k
R10 vin1 n12 10k
${prefix}11 n14 vb3 vdd vdd ${pmos} ${mir}
${prefix}12 n16 vb3 vdd vdd ${pmos} ${mir}
${prefix}13 vout2 vb2 n14 vdd ${pmos} ${mir}
${prefix}14 vout1 vb2 n16 vdd ${pmos} ${mir}
C15 n11 vdd 1p
C16 n12 vdd 1p
.ends blk_at_0295
