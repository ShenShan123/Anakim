* Adapted from Analog Circuits SKY130. analogtobi_3320, clock. See docs/blocks.md.
.subckt blk_at_3320_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n13 vss ${nmos} ${width}
${prefix}2 n10 n16 n13 vss ${nmos} ${width}
${prefix}3 n13 n11 vss vss ${nmos} ${width}
${prefix}4 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}5 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n11 n11 vss vss ${nmos} ${width}
${prefix}7 n10 n12 vss vss ${nmos} ${width}
${prefix}8 n11 n10 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n12 vss vss ${nmos} ${width}
${prefix}11 n9 n12 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n12 vb1 vdd vdd ${pmos} ${mir}
R14 n12 n9 10k
${prefix}15 vin1 n17 n14 vss ${nmos} ${width}
${prefix}16 n15 n18 n16 vss ${nmos} ${width}
${prefix}17 n15 n17 vss vss ${nmos} ${width}
${prefix}18 n14 n18 vss vss ${nmos} ${width}
C19 n16 vout1 1p
C20 n15 n14 1p
${prefix}21 vss n7 n17 vss ${nmos} ${width}
${prefix}22 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n7 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n7 n17 vdd ${pmos} ${mir}
${prefix}25 vss n8 n18 vss ${nmos} ${width}
${prefix}26 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n8 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n8 n18 vdd ${pmos} ${mir}
.ends blk_at_3320_clock
