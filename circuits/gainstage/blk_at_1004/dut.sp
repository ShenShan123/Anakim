* Adapted from Analog Circuits SKY130. analogtobi_1004, core. See docs/blocks.md.
.subckt blk_at_1004 vb1 vb2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout1 n9 vdd vdd ${pmos} ${mir}
${prefix}2 n12 n9 vdd vdd ${pmos} ${mir}
${prefix}3 vout2 n11 vdd vdd ${pmos} ${mir}
${prefix}4 n8 n11 vdd vdd ${pmos} ${mir}
${prefix}5 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n9 vb1 vdd vdd ${pmos} ${mir}
C7 vout2 n13 1p
C8 vout1 n14 1p
R9 n13 n11 10k
R10 n14 n9 10k
${prefix}11 n12 n12 vss vss ${nmos} ${width}
${prefix}12 vout2 n12 vss vss ${nmos} ${width}
${prefix}13 n10 vb2 vss vss ${nmos} ${width}
${prefix}14 n8 n8 vss vss ${nmos} ${width}
${prefix}15 vout1 n8 vss vss ${nmos} ${width}
${prefix}16 n11 vin2 n10 vss ${nmos} ${width}
${prefix}17 n9 vin1 n10 vss ${nmos} ${width}
.ends blk_at_1004
