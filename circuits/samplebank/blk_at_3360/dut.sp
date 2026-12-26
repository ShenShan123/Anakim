* Adapted from Analog Circuits SKY130. analogtobi_3360, core. See docs/blocks.md.
.subckt blk_at_3360 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n9 vss ${nmos} ${width}
${prefix}2 n8 n15 n9 vss ${nmos} ${width}
${prefix}3 n9 n6 vss vss ${nmos} ${width}
${prefix}4 n8 n10 n11 vdd ${pmos} ${mir}
${prefix}5 vout1 n10 n12 vdd ${pmos} ${mir}
${prefix}6 n12 n8 vdd vdd ${pmos} ${mir}
${prefix}7 n11 n8 vdd vdd ${pmos} ${mir}
${prefix}8 n6 n6 vss vss ${nmos} ${width}
${prefix}9 n6 n7 vdd vdd ${pmos} ${mir}
R10 vdd n16 10k
R11 n7 vss 10k
${prefix}12 n7 n7 n16 vdd ${pmos} ${mir}
${prefix}13 vin1 vclk1 n13 vss ${nmos} ${width}
${prefix}14 n14 vclk2 n15 vss ${nmos} ${width}
${prefix}15 n14 vclk1 vss vss ${nmos} ${width}
${prefix}16 n13 vclk2 vss vss ${nmos} ${width}
C17 n15 vout1 1p
C18 n14 n13 1p
.ends blk_at_3360
