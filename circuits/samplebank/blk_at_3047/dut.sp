* Adapted from Analog Circuits SKY130. analogtobi_3047, core. See docs/blocks.md.
.subckt blk_at_3047 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n11 vss vss ${nmos} ${width}
${prefix}2 n11 n11 vss vss ${nmos} ${width}
${prefix}3 vout1 n11 n7 n12 ${pmos} ${mir}
${prefix}4 n11 vss n7 n12 ${pmos} ${mir}
${prefix}5 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n8 vb1 vss vss ${nmos} ${width}
${prefix}7 vb1 vb1 vss vss ${nmos} ${width}
${prefix}8 n13 n9 vss vss ${nmos} ${width}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n13 vdd vdd ${pmos} ${mir}
${prefix}11 n13 n13 vdd vdd ${pmos} ${mir}
R12 vdd n9 10k
${prefix}13 n9 n9 vss vss ${nmos} ${width}
${prefix}14 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}15 n10 vclk2 n11 vss ${nmos} ${width}
C16 n11 vout1 1p
C17 n10 vss 1p
.ends blk_at_3047
