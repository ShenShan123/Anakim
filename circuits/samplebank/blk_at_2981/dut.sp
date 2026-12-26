* Adapted from Analog Circuits SKY130. analogtobi_2981, core. See docs/blocks.md.
.subckt blk_at_2981 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n13 vss vss ${nmos} ${width}
${prefix}2 n13 n12 vss vss ${nmos} ${width}
${prefix}3 n12 n12 vss vss ${nmos} ${width}
${prefix}4 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}5 n11 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n13 n10 n11 n14 ${pmos} ${mir}
${prefix}7 n12 vss n11 n14 ${pmos} ${mir}
C8 vout1 n13 1p
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n7 n8 vss vss ${nmos} ${width}
${prefix}11 vb1 n7 vdd vdd ${pmos} ${mir}
${prefix}12 n7 n7 vdd vdd ${pmos} ${mir}
R13 vdd n8 10k
${prefix}14 n15 n8 vss vss ${nmos} ${width}
${prefix}15 n8 n8 vss vss ${nmos} ${width}
${prefix}16 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}17 n8 n15 vdd vdd ${pmos} ${mir}
${prefix}18 vin1 vclk1 n9 vss ${nmos} ${width}
${prefix}19 n9 vclk2 n10 vss ${nmos} ${width}
C20 n10 vout1 1p
C21 n9 vss 1p
.ends blk_at_2981
