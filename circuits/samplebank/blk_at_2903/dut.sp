* Adapted from Analog Circuits SKY130. analogtobi_2903, core. See docs/blocks.md.
.subckt blk_at_2903 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n9 n8 n12 ${pmos} ${mir}
${prefix}2 n10 vss n8 n12 ${pmos} ${mir}
${prefix}3 n8 n6 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n11 n14 vss ${nmos} ${width}
${prefix}5 n10 n11 n13 vss ${nmos} ${width}
${prefix}6 n14 n10 vss vss ${nmos} ${width}
${prefix}7 n13 n10 vss vss ${nmos} ${width}
${prefix}8 n6 n7 vss vss ${nmos} ${width}
${prefix}9 n6 n6 vdd vdd ${pmos} ${mir}
R10 vdd n7 10k
${prefix}11 n15 n7 vss vss ${nmos} ${width}
${prefix}12 n7 n7 vss vss ${nmos} ${width}
${prefix}13 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}14 n7 n15 vdd vdd ${pmos} ${mir}
${prefix}15 vin1 vclk1 n8 vss ${nmos} ${width}
${prefix}16 n8 vclk2 n9 vss ${nmos} ${width}
C17 n9 vout1 1p
C18 n8 vss 1p
.ends blk_at_2903
