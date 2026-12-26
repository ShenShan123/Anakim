* Adapted from Analog Circuits SKY130. analogtobi_3316, clock. See docs/blocks.md.
.subckt blk_at_3316_clock vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n14 vss ${nmos} ${width}
${prefix}2 vb1 n17 n14 vss ${nmos} ${width}
${prefix}3 n14 n11 vss vss ${nmos} ${width}
${prefix}4 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n11 n11 vss vss ${nmos} ${width}
${prefix}7 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n12 vb3 vb2 vss ${nmos} ${width}
${prefix}9 vb3 vb2 vss vss ${nmos} ${width}
${prefix}10 vb2 n13 vss vss ${nmos} ${width}
${prefix}11 n13 n13 vss vss ${nmos} ${width}
${prefix}12 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}13 vb3 n12 vdd vdd ${pmos} ${mir}
${prefix}14 n13 n12 vdd vdd ${pmos} ${mir}
${prefix}15 vin1 n18 n15 vss ${nmos} ${width}
${prefix}16 n16 n19 n17 vss ${nmos} ${width}
${prefix}17 n16 n18 vss vss ${nmos} ${width}
${prefix}18 n15 n19 vss vss ${nmos} ${width}
C19 n17 vout1 1p
C20 n16 n15 1p
${prefix}21 vss n9 n18 vss ${nmos} ${width}
${prefix}22 n9 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n9 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n9 n18 vdd ${pmos} ${mir}
${prefix}25 vss n10 n19 vss ${nmos} ${width}
${prefix}26 n10 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n10 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n10 n19 vdd ${pmos} ${mir}
.ends blk_at_3316_clock
