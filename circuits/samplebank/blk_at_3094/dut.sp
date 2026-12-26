* Adapted from Analog Circuits SKY130. analogtobi_3094, core. See docs/blocks.md.
.subckt blk_at_3094 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n11 vss ${nmos} ${width}
${prefix}2 n13 n12 n11 vss ${nmos} ${width}
${prefix}3 n11 vb1 vss vss ${nmos} ${width}
${prefix}4 n13 n9 n8 vdd ${pmos} ${mir}
${prefix}5 vout1 n9 n7 vdd ${pmos} ${mir}
${prefix}6 n7 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n8 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n9 n10 vss vss ${nmos} ${width}
${prefix}9 n14 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n9 n9 n14 vdd ${pmos} ${mir}
R11 vdd n10 10k
${prefix}12 n15 n10 vss vss ${nmos} ${width}
${prefix}13 n10 n10 vss vss ${nmos} ${width}
${prefix}14 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}15 n10 n15 vdd vdd ${pmos} ${mir}
${prefix}16 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}17 n11 vclk2 n12 vss ${nmos} ${width}
C18 n12 vout1 1p
C19 n11 vss 1p
.ends blk_at_3094
