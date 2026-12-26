* Adapted from Analog Circuits SKY130. analogtobi_1009, core. See docs/blocks.md.
.subckt blk_at_1009 vb1 vb2 vb3 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 n10 vb1 vdd ${pmos} ${mir}
${prefix}2 vout1 n9 vb1 vdd ${pmos} ${mir}
${prefix}3 n10 vb2 vdd vdd ${pmos} ${mir}
${prefix}4 n9 vb2 vdd vdd ${pmos} ${mir}
${prefix}5 vb1 vout2 vdd vdd ${pmos} ${mir}
${prefix}6 vb1 vout1 vdd vdd ${pmos} ${mir}
C7 vout2 n11 1p
C8 vout1 n12 1p
R9 n11 n10 10k
R10 n12 n9 10k
${prefix}11 vout1 vb3 vss vss ${nmos} ${width}
${prefix}12 vout2 vb3 vss vss ${nmos} ${width}
${prefix}13 n13 vb3 vss vss ${nmos} ${width}
${prefix}14 n10 vin2 n13 vss ${nmos} ${width}
${prefix}15 n9 vin1 n13 vss ${nmos} ${width}
.ends blk_at_1009
