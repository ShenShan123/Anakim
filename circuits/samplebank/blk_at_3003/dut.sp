* Adapted from Analog Circuits SKY130. analogtobi_3003, core. See docs/blocks.md.
.subckt blk_at_3003 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n12 vss vss ${nmos} ${width}
${prefix}2 n12 n11 vss vss ${nmos} ${width}
${prefix}3 n11 n11 vss vss ${nmos} ${width}
${prefix}4 vout1 n6 vdd vdd ${pmos} ${mir}
${prefix}5 n10 n6 vdd vdd ${pmos} ${mir}
${prefix}6 n12 n9 n10 n13 ${pmos} ${mir}
${prefix}7 n11 vss n10 n13 ${pmos} ${mir}
C8 vout1 n12 1p
${prefix}9 n6 n7 vss vss ${nmos} ${width}
${prefix}10 n6 n6 vdd vdd ${pmos} ${mir}
R11 vdd n7 10k
${prefix}12 n14 n7 vss vss ${nmos} ${width}
${prefix}13 n7 n7 vss vss ${nmos} ${width}
${prefix}14 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}15 n7 n14 vdd vdd ${pmos} ${mir}
${prefix}16 vin1 vclk1 n8 vss ${nmos} ${width}
${prefix}17 n8 vclk2 n9 vss ${nmos} ${width}
C18 n9 vout1 1p
C19 n8 vss 1p
.ends blk_at_3003
