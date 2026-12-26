* Adapted from Analog Circuits SKY130. analogtobi_2791, clock. See docs/blocks.md.
.subckt blk_at_2791_clock vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n16 vss ${nmos} ${width}
${prefix}2 vb1 n14 n16 vss ${nmos} ${width}
${prefix}3 n16 n11 vss vss ${nmos} ${width}
${prefix}4 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n11 n11 vss vss ${nmos} ${width}
${prefix}7 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n12 vb3 vb2 vss ${nmos} ${width}
${prefix}9 vb3 vb2 vss vss ${nmos} ${width}
${prefix}10 vb2 n15 vss vss ${nmos} ${width}
${prefix}11 n15 n15 vss vss ${nmos} ${width}
${prefix}12 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}13 vb3 n12 vdd vdd ${pmos} ${mir}
${prefix}14 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}15 vin1 n17 n13 vss ${nmos} ${width}
${prefix}16 n13 n18 n14 vss ${nmos} ${width}
C17 n14 vout1 1p
C18 n13 vss 1p
${prefix}19 vss n9 n17 vss ${nmos} ${width}
${prefix}20 n9 vclk1 vdd vdd ${pmos} ${mir}
${prefix}21 n9 vclk1 vss vss ${nmos} ${width}
${prefix}22 vdd n9 n17 vdd ${pmos} ${mir}
${prefix}23 vss n10 n18 vss ${nmos} ${width}
${prefix}24 n10 vclk2 vdd vdd ${pmos} ${mir}
${prefix}25 n10 vclk2 vss vss ${nmos} ${width}
${prefix}26 vdd n10 n18 vdd ${pmos} ${mir}
.ends blk_at_2791_clock
