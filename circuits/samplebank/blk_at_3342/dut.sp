* Adapted from Analog Circuits SKY130. analogtobi_3342, core. See docs/blocks.md.
.subckt blk_at_3342 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n9 vss ${nmos} ${width}
${prefix}2 n6 n12 n9 vss ${nmos} ${width}
${prefix}3 n9 n7 vss vss ${nmos} ${width}
${prefix}4 vout1 n6 vdd vdd ${pmos} ${mir}
${prefix}5 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}6 n6 n7 vss vss ${nmos} ${width}
${prefix}7 n7 n7 vss vss ${nmos} ${width}
${prefix}8 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}9 n7 n8 vdd vdd ${pmos} ${mir}
R10 vdd n13 10k
R11 n8 vss 10k
${prefix}12 n8 n8 n13 vdd ${pmos} ${mir}
${prefix}13 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}14 n11 vclk2 n12 vss ${nmos} ${width}
${prefix}15 n11 vclk1 vss vss ${nmos} ${width}
${prefix}16 n10 vclk2 vss vss ${nmos} ${width}
C17 n12 vout1 1p
C18 n11 n10 1p
.ends blk_at_3342
