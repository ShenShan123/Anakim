* Adapted from Analog Circuits SKY130. analogtobi_2830, core. See docs/blocks.md.
.subckt blk_at_2830 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n11 vss ${nmos} ${width}
${prefix}2 n6 n10 n11 vss ${nmos} ${width}
${prefix}3 n11 n7 vss vss ${nmos} ${width}
${prefix}4 vout1 n6 vdd vdd ${pmos} ${mir}
${prefix}5 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n7 vss vss ${nmos} ${width}
${prefix}7 n6 n12 vss vss ${nmos} ${width}
${prefix}8 n12 n12 vss vss ${nmos} ${width}
${prefix}9 n7 n6 vdd vdd ${pmos} ${mir}
${prefix}10 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}11 n12 n8 vdd vdd ${pmos} ${mir}
R12 vdd n12 10k
R13 n8 vss 10k
${prefix}14 n8 n8 n12 vdd ${pmos} ${mir}
${prefix}15 vin1 vclk1 n9 vss ${nmos} ${width}
${prefix}16 n9 vclk2 n10 vss ${nmos} ${width}
C17 n10 vout1 1p
C18 n9 vss 1p
.ends blk_at_2830
