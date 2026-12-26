* Adapted from Analog Circuits SKY130. analogtobi_3073, clock. See docs/blocks.md.
.subckt blk_at_3073_clock vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n15 vss vss ${nmos} ${width}
${prefix}2 n15 n15 vss vss ${nmos} ${width}
${prefix}3 vout1 n15 n11 n16 ${pmos} ${mir}
${prefix}4 n15 vss n11 n16 ${pmos} ${mir}
${prefix}5 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}6 n12 vb1 vss vss ${nmos} ${width}
${prefix}7 vb1 vb1 vss vss ${nmos} ${width}
${prefix}8 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}9 vb1 n13 vdd vdd ${pmos} ${mir}
${prefix}10 n13 vb3 vb2 vss ${nmos} ${width}
${prefix}11 vb3 vb2 vss vss ${nmos} ${width}
${prefix}12 vb2 n17 vss vss ${nmos} ${width}
${prefix}13 n17 n17 vss vss ${nmos} ${width}
${prefix}14 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}15 vb3 n13 vdd vdd ${pmos} ${mir}
${prefix}16 n17 n13 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 n18 n14 vss ${nmos} ${width}
${prefix}18 n14 n19 n15 vss ${nmos} ${width}
C19 n15 vout1 1p
C20 n14 vss 1p
${prefix}21 vss n9 n18 vss ${nmos} ${width}
${prefix}22 n9 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n9 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n9 n18 vdd ${pmos} ${mir}
${prefix}25 vss n10 n19 vss ${nmos} ${width}
${prefix}26 n10 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n10 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n10 n19 vdd ${pmos} ${mir}
.ends blk_at_3073_clock
