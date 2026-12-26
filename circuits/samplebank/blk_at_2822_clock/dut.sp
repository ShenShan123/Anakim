* Adapted from Analog Circuits SKY130. analogtobi_2822, clock. See docs/blocks.md.
.subckt blk_at_2822_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n16 vss ${nmos} ${width}
${prefix}2 n10 n14 n16 vss ${nmos} ${width}
${prefix}3 n16 n11 vss vss ${nmos} ${width}
${prefix}4 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}5 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n10 n11 vss vss ${nmos} ${width}
${prefix}7 n11 n11 vss vss ${nmos} ${width}
${prefix}8 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}10 n12 vb2 vb1 vss ${nmos} ${width}
${prefix}11 vb2 vb1 vss vss ${nmos} ${width}
${prefix}12 vb1 n15 vss vss ${nmos} ${width}
${prefix}13 n15 n15 vss vss ${nmos} ${width}
${prefix}14 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}15 vb2 n12 vdd vdd ${pmos} ${mir}
${prefix}16 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 n17 n13 vss ${nmos} ${width}
${prefix}18 n13 n18 n14 vss ${nmos} ${width}
C19 n14 vout1 1p
C20 n13 vss 1p
${prefix}21 vss n8 n17 vss ${nmos} ${width}
${prefix}22 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n8 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n8 n17 vdd ${pmos} ${mir}
${prefix}25 vss n9 n18 vss ${nmos} ${width}
${prefix}26 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n9 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n9 n18 vdd ${pmos} ${mir}
.ends blk_at_2822_clock
