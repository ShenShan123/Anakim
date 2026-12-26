* Adapted from Analog Circuits SKY130. analogtobi_3143, core. See docs/blocks.md.
.subckt blk_at_3143 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}2 n10 n13 vdd vdd ${pmos} ${mir}
${prefix}3 n15 n10 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}5 n15 n15 vss vss ${nmos} ${width}
${prefix}6 n12 vss n11 vss ${nmos} ${width}
${prefix}7 n10 n10 n11 vss ${nmos} ${width}
${prefix}8 n11 n7 vss vss ${nmos} ${width}
${prefix}9 vout1 n15 vss vss ${nmos} ${width}
${prefix}10 vb1 n7 vss vss ${nmos} ${width}
${prefix}11 n7 n7 vss vss ${nmos} ${width}
${prefix}12 n16 n8 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n7 n16 vdd vdd ${pmos} ${mir}
${prefix}15 n16 n16 vdd vdd ${pmos} ${mir}
R16 n8 n14 10k
R17 vdd n14 10k
R18 vdd n8 10k
${prefix}19 n14 n8 vss vss ${nmos} ${width}
${prefix}20 n8 n8 vss vss ${nmos} ${width}
${prefix}21 vin1 vclk1 n9 vss ${nmos} ${width}
${prefix}22 n9 vclk2 n10 vss ${nmos} ${width}
C23 n10 vout1 1p
C24 n9 vss 1p
.ends blk_at_3143
