* Adapted from Analog Circuits SKY130. analogtobi_2685, core. See docs/blocks.md.
.subckt blk_at_2685 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n12 n12 vss vss ${nmos} ${width}
${prefix}2 vout1 n12 vss vss ${nmos} ${width}
${prefix}3 n11 vss n10 vss ${nmos} ${width}
${prefix}4 n8 n9 n10 vss ${nmos} ${width}
${prefix}5 n10 n6 vss vss ${nmos} ${width}
${prefix}6 n12 n8 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}10 n6 n6 vss vss ${nmos} ${width}
${prefix}11 n6 n7 vdd vdd ${pmos} ${mir}
R12 n7 vss 10k
${prefix}13 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}14 vin1 vclk1 n8 vss ${nmos} ${width}
${prefix}15 n8 vclk2 n9 vss ${nmos} ${width}
C16 n9 vout1 1p
C17 n8 vss 1p
.ends blk_at_2685
