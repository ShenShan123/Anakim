* Adapted from Analog Circuits SKY130. analogtobi_2837, core. See docs/blocks.md.
.subckt blk_at_2837 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n11 vss ${nmos} ${width}
${prefix}2 n9 n10 n11 vss ${nmos} ${width}
${prefix}3 n11 n7 vss vss ${nmos} ${width}
${prefix}4 n9 n13 n14 vdd ${pmos} ${mir}
${prefix}5 vout1 n13 n15 vdd ${pmos} ${mir}
${prefix}6 n15 n9 vdd vdd ${pmos} ${mir}
${prefix}7 n14 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n7 n7 vss vss ${nmos} ${width}
${prefix}9 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}11 vb1 n8 vdd vdd ${pmos} ${mir}
R12 n12 vss 10k
${prefix}13 vb1 vb1 vss vss ${nmos} ${width}
${prefix}14 n8 vb1 n12 vss ${nmos} ${width}
${prefix}15 vin1 vclk1 n9 vss ${nmos} ${width}
${prefix}16 n9 vclk2 n10 vss ${nmos} ${width}
C17 n10 vout1 1p
C18 n9 vss 1p
.ends blk_at_2837
