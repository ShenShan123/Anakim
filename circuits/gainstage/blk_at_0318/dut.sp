* Adapted from Analog Circuits SKY130. analogtobi_0318, core. See docs/blocks.md.
.subckt blk_at_0318 ib1 vb1 vb2 vb3 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout1 ib1 vss vss ${nmos} ${width}
${prefix}2 vout2 ib1 vss vss ${nmos} ${width}
${prefix}3 n13 vin1 n16 vss ${nmos} ${width}
${prefix}4 n15 vin2 n16 vss ${nmos} ${width}
${prefix}5 n10 vb1 n13 vss ${nmos} ${width}
${prefix}6 n11 vb1 n15 vss ${nmos} ${width}
${prefix}7 n16 n11 vss vss ${nmos} ${width}
${prefix}8 n16 n10 vss vss ${nmos} ${width}
R9 vout2 ib1 10k
R10 ib1 vout1 10k
${prefix}11 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}12 vout2 n11 vdd vdd ${pmos} ${mir}
${prefix}13 n10 vb2 n12 vdd ${pmos} ${mir}
${prefix}14 n11 vb2 n14 vdd ${pmos} ${mir}
${prefix}15 n12 vb3 vdd vdd ${pmos} ${mir}
${prefix}16 n14 vb3 vdd vdd ${pmos} ${mir}
.ends blk_at_0318
