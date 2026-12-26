* Adapted from Analog Circuits SKY130. analogtobi_3349, core. See docs/blocks.md.
.subckt blk_at_3349 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n11 vss ${nmos} ${width}
${prefix}2 n8 n14 n11 vss ${nmos} ${width}
${prefix}3 n11 n9 vss vss ${nmos} ${width}
${prefix}4 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n9 n9 vss vss ${nmos} ${width}
${prefix}7 n8 n15 vss vss ${nmos} ${width}
${prefix}8 n15 n15 vss vss ${nmos} ${width}
${prefix}9 n9 n8 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}11 n15 n10 vdd vdd ${pmos} ${mir}
${prefix}12 n10 vb1 vss vss ${nmos} ${width}
${prefix}13 n7 vb1 vss vss ${nmos} ${width}
${prefix}14 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}15 vb1 n10 vdd vdd ${pmos} ${mir}
R16 vb1 n7 10k
${prefix}17 vin1 vclk1 n12 vss ${nmos} ${width}
${prefix}18 n13 vclk2 n14 vss ${nmos} ${width}
${prefix}19 n13 vclk1 vss vss ${nmos} ${width}
${prefix}20 n12 vclk2 vss vss ${nmos} ${width}
C21 n14 vout1 1p
C22 n13 n12 1p
.ends blk_at_3349
