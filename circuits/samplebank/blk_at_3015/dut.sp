* Adapted from Analog Circuits SKY130. analogtobi_3015, core. See docs/blocks.md.
.subckt blk_at_3015 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n15 vss vss ${nmos} ${width}
${prefix}2 n15 n14 vss vss ${nmos} ${width}
${prefix}3 n14 n14 vss vss ${nmos} ${width}
${prefix}4 vout1 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n13 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n15 n12 n13 n16 ${pmos} ${mir}
${prefix}7 n14 vss n13 n16 ${pmos} ${mir}
C8 vout1 n15 1p
${prefix}9 n9 vb1 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vss vss ${nmos} ${width}
${prefix}11 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n10 vdd vdd ${pmos} ${mir}
${prefix}13 n10 vb2 vss vss ${nmos} ${width}
${prefix}14 n8 vb2 vss vss ${nmos} ${width}
${prefix}15 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}16 vb2 n10 vdd vdd ${pmos} ${mir}
R17 vb2 n8 10k
${prefix}18 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}19 n11 vclk2 n12 vss ${nmos} ${width}
C20 n12 vout1 1p
C21 n11 vss 1p
.ends blk_at_3015
