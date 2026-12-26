* Adapted from Analog Circuits SKY130. analogtobi_2939, core. See docs/blocks.md.
.subckt blk_at_2939 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n10 vss vss ${nmos} ${width}
${prefix}2 n7 vss n15 vss ${nmos} ${width}
${prefix}3 n9 n13 n15 vss ${nmos} ${width}
${prefix}4 n15 n10 vss vss ${nmos} ${width}
${prefix}5 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n7 vdd vdd ${pmos} ${mir}
C8 vout1 n7 1p
${prefix}9 n10 n10 vss vss ${nmos} ${width}
${prefix}10 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}11 n8 n8 vss vss ${nmos} ${width}
${prefix}12 n14 n8 vss vss ${nmos} ${width}
${prefix}13 n11 vb1 n14 vss ${nmos} ${width}
${prefix}14 vb1 vb1 vss vss ${nmos} ${width}
${prefix}15 n8 n11 vdd vdd ${pmos} ${mir}
${prefix}16 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}17 vb1 n11 vdd vdd ${pmos} ${mir}
${prefix}18 vin1 vclk1 n12 vss ${nmos} ${width}
${prefix}19 n12 vclk2 n13 vss ${nmos} ${width}
C20 n13 vout1 1p
C21 n12 vss 1p
.ends blk_at_2939
