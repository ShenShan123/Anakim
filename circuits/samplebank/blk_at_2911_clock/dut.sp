* Adapted from Analog Circuits SKY130. analogtobi_2911, clock. See docs/blocks.md.
.subckt blk_at_2911_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n13 n12 n17 ${pmos} ${mir}
${prefix}2 n14 vss n12 n17 ${pmos} ${mir}
${prefix}3 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n16 n19 vss ${nmos} ${width}
${prefix}5 n14 n16 n18 vss ${nmos} ${width}
${prefix}6 n19 n14 vss vss ${nmos} ${width}
${prefix}7 n18 n14 vss vss ${nmos} ${width}
${prefix}8 n10 n11 vss vss ${nmos} ${width}
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n9 n9 vss vss ${nmos} ${width}
${prefix}11 n15 n9 vss vss ${nmos} ${width}
${prefix}12 vb1 n11 n15 vss ${nmos} ${width}
${prefix}13 n11 n11 vss vss ${nmos} ${width}
${prefix}14 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}16 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 n20 n12 vss ${nmos} ${width}
${prefix}18 n12 n21 n13 vss ${nmos} ${width}
C19 n13 vout1 1p
C20 n12 vss 1p
${prefix}21 vss n7 n20 vss ${nmos} ${width}
${prefix}22 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n7 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n7 n20 vdd ${pmos} ${mir}
${prefix}25 vss n8 n21 vss ${nmos} ${width}
${prefix}26 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n8 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n8 n21 vdd ${pmos} ${mir}
.ends blk_at_2911_clock
