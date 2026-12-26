* Adapted from Analog Circuits SKY130. analogtobi_2962, core. See docs/blocks.md.
.subckt blk_at_2962 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n10 vss vss ${nmos} ${width}
${prefix}2 n7 vss n14 vss ${nmos} ${width}
${prefix}3 n9 n13 n14 vss ${nmos} ${width}
${prefix}4 n14 n10 vss vss ${nmos} ${width}
${prefix}5 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n7 vdd vdd ${pmos} ${mir}
C8 vout1 n7 1p
${prefix}9 vb1 n10 vss vss ${nmos} ${width}
${prefix}10 n10 n10 vss vss ${nmos} ${width}
${prefix}11 n15 n11 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n10 n15 vdd vdd ${pmos} ${mir}
${prefix}14 n15 n15 vdd vdd ${pmos} ${mir}
R15 n8 vss 10k
R16 vdd n11 10k
${prefix}17 n11 n11 n8 vss ${nmos} ${width}
${prefix}18 vin1 vclk1 n12 vss ${nmos} ${width}
${prefix}19 n12 vclk2 n13 vss ${nmos} ${width}
C20 n13 vout1 1p
C21 n12 vss 1p
.ends blk_at_2962
