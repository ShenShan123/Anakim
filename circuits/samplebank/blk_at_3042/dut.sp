* Adapted from Analog Circuits SKY130. analogtobi_3042, core. See docs/blocks.md.
.subckt blk_at_3042 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n12 vss vss ${nmos} ${width}
${prefix}2 n12 n12 vss vss ${nmos} ${width}
${prefix}3 vout1 n12 n8 n13 ${pmos} ${mir}
${prefix}4 n12 vss n8 n13 ${pmos} ${mir}
${prefix}5 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}6 vb1 vb1 vss vss ${nmos} ${width}
${prefix}7 n9 n10 vss vss ${nmos} ${width}
${prefix}8 vb1 n9 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
R10 n7 vss 10k
R11 vdd n10 10k
${prefix}12 n10 n10 n7 vss ${nmos} ${width}
${prefix}13 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}14 n11 vclk2 n12 vss ${nmos} ${width}
C15 n12 vout1 1p
C16 n11 vss 1p
.ends blk_at_3042
