* Adapted from Analog Circuits SKY130. analogtobi_2987, core. See docs/blocks.md.
.subckt blk_at_2987 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n15 vss vss ${nmos} ${width}
${prefix}2 n15 n14 vss vss ${nmos} ${width}
${prefix}3 n14 n14 vss vss ${nmos} ${width}
${prefix}4 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n13 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n15 n11 n13 n16 ${pmos} ${mir}
${prefix}7 n14 vss n13 n16 ${pmos} ${mir}
C8 vout1 n15 1p
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n8 n9 vss vss ${nmos} ${width}
${prefix}11 vb1 n8 vdd vdd ${pmos} ${mir}
${prefix}12 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}13 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}14 n9 vb2 vdd vdd ${pmos} ${mir}
R15 n12 vss 10k
${prefix}16 n9 n9 vss vss ${nmos} ${width}
${prefix}17 vb2 n9 n12 vss ${nmos} ${width}
${prefix}18 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}19 n10 vclk2 n11 vss ${nmos} ${width}
C20 n11 vout1 1p
C21 n10 vss 1p
.ends blk_at_2987
