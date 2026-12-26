* Adapted from Analog Circuits SKY130. analogtobi_3068, core. See docs/blocks.md.
.subckt blk_at_3068 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n11 vss vss ${nmos} ${width}
${prefix}2 n11 n11 vss vss ${nmos} ${width}
${prefix}3 vout1 n11 n7 n12 ${pmos} ${mir}
${prefix}4 n11 vss n7 n12 ${pmos} ${mir}
${prefix}5 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n8 vb1 vss vss ${nmos} ${width}
${prefix}7 vb1 vb1 vss vss ${nmos} ${width}
${prefix}8 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}9 vb1 n9 vdd vdd ${pmos} ${mir}
R10 vdd n13 10k
R11 n9 vss 10k
${prefix}12 n9 n9 n13 vdd ${pmos} ${mir}
${prefix}13 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}14 n10 vclk2 n11 vss ${nmos} ${width}
C15 n11 vout1 1p
C16 n10 vss 1p
.ends blk_at_3068
