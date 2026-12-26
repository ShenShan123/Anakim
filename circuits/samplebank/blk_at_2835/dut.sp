* Adapted from Analog Circuits SKY130. analogtobi_2835, core. See docs/blocks.md.
.subckt blk_at_2835 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n10 vss ${nmos} ${width}
${prefix}2 n8 n9 n10 vss ${nmos} ${width}
${prefix}3 n10 n6 vss vss ${nmos} ${width}
${prefix}4 n8 n11 n12 vdd ${pmos} ${mir}
${prefix}5 vout1 n11 n13 vdd ${pmos} ${mir}
${prefix}6 n13 n8 vdd vdd ${pmos} ${mir}
${prefix}7 n12 n8 vdd vdd ${pmos} ${mir}
${prefix}8 n6 n6 vss vss ${nmos} ${width}
${prefix}9 n6 n7 vdd vdd ${pmos} ${mir}
R10 vdd n14 10k
R11 n7 vss 10k
${prefix}12 n7 n7 n14 vdd ${pmos} ${mir}
${prefix}13 vin1 vclk1 n8 vss ${nmos} ${width}
${prefix}14 n8 vclk2 n9 vss ${nmos} ${width}
C15 n9 vout1 1p
C16 n8 vss 1p
.ends blk_at_2835
