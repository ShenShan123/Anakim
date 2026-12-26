* Adapted from Analog Circuits SKY130. analogtobi_3107, core. See docs/blocks.md.
.subckt blk_at_3107 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n13 n9 n7 vss ${nmos} ${width}
${prefix}2 vout1 n9 n8 vss ${nmos} ${width}
${prefix}3 n8 n13 vss vss ${nmos} ${width}
${prefix}4 n7 n13 vss vss ${nmos} ${width}
${prefix}5 n12 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n12 n12 n14 ${pmos} ${mir}
${prefix}7 n13 vss n12 n14 ${pmos} ${mir}
${prefix}8 n15 n9 vss vss ${nmos} ${width}
${prefix}9 n9 n9 n15 vss ${nmos} ${width}
${prefix}10 n9 n10 vdd vdd ${pmos} ${mir}
R11 n10 vss 10k
${prefix}12 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}13 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}14 n11 vclk2 n12 vss ${nmos} ${width}
C15 n12 vout1 1p
C16 n11 vss 1p
.ends blk_at_3107
