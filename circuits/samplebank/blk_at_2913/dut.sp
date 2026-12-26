* Adapted from Analog Circuits SKY130. analogtobi_2913, core. See docs/blocks.md.
.subckt blk_at_2913 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n10 n9 n13 ${pmos} ${mir}
${prefix}2 n11 vss n9 n13 ${pmos} ${mir}
${prefix}3 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n12 n15 vss ${nmos} ${width}
${prefix}5 n11 n12 n14 vss ${nmos} ${width}
${prefix}6 n15 n11 vss vss ${nmos} ${width}
${prefix}7 n14 n11 vss vss ${nmos} ${width}
${prefix}8 n7 n8 vss vss ${nmos} ${width}
${prefix}9 n7 n7 vdd vdd ${pmos} ${mir}
R10 n6 vss 10k
R11 vdd n8 10k
${prefix}12 n8 n8 n6 vss ${nmos} ${width}
${prefix}13 vin1 vclk1 n9 vss ${nmos} ${width}
${prefix}14 n9 vclk2 n10 vss ${nmos} ${width}
C15 n10 vout1 1p
C16 n9 vss 1p
.ends blk_at_2913
