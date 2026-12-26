* Adapted from Analog Circuits SKY130. analogtobi_3117, core. See docs/blocks.md.
.subckt blk_at_3117 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}2 n9 n12 vdd vdd ${pmos} ${mir}
${prefix}3 n14 n9 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}5 n14 n14 vss vss ${nmos} ${width}
${prefix}6 n11 vss n10 vss ${nmos} ${width}
${prefix}7 n9 n9 n10 vss ${nmos} ${width}
${prefix}8 n10 n6 vss vss ${nmos} ${width}
${prefix}9 vout1 n14 vss vss ${nmos} ${width}
${prefix}10 n6 n6 vss vss ${nmos} ${width}
${prefix}11 n6 n7 vdd vdd ${pmos} ${mir}
R12 vdd n13 10k
R13 n7 vss 10k
${prefix}14 n7 n7 n13 vdd ${pmos} ${mir}
${prefix}15 vin1 vclk1 n8 vss ${nmos} ${width}
${prefix}16 n8 vclk2 n9 vss ${nmos} ${width}
C17 n9 vout1 1p
C18 n8 vss 1p
.ends blk_at_3117
