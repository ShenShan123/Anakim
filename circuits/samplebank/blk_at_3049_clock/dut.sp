* Adapted from Analog Circuits SKY130. analogtobi_3049, clock. See docs/blocks.md.
.subckt blk_at_3049_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n14 vss vss ${nmos} ${width}
${prefix}2 n14 n14 vss vss ${nmos} ${width}
${prefix}3 vout1 n14 n10 n15 ${pmos} ${mir}
${prefix}4 n14 vss n10 n15 ${pmos} ${mir}
${prefix}5 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n11 vb1 vss vss ${nmos} ${width}
${prefix}7 vb1 vb1 vss vss ${nmos} ${width}
${prefix}8 n17 n12 vss vss ${nmos} ${width}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n17 vdd vdd ${pmos} ${mir}
${prefix}11 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}12 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}13 n12 vb2 vdd vdd ${pmos} ${mir}
R14 n16 vss 10k
${prefix}15 n12 n12 vss vss ${nmos} ${width}
${prefix}16 vb2 n12 n16 vss ${nmos} ${width}
${prefix}17 vin1 n18 n13 vss ${nmos} ${width}
${prefix}18 n13 n19 n14 vss ${nmos} ${width}
C19 n14 vout1 1p
C20 n13 vss 1p
${prefix}21 vss n8 n18 vss ${nmos} ${width}
${prefix}22 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n8 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n8 n18 vdd ${pmos} ${mir}
${prefix}25 vss n9 n19 vss ${nmos} ${width}
${prefix}26 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n9 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n9 n19 vdd ${pmos} ${mir}
.ends blk_at_3049_clock
