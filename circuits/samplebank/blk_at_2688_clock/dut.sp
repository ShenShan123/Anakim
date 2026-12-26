* Adapted from Analog Circuits SKY130. analogtobi_2688, clock. See docs/blocks.md.
.subckt blk_at_2688_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n16 n16 vss vss ${nmos} ${width}
${prefix}2 vout1 n16 vss vss ${nmos} ${width}
${prefix}3 n15 vss n14 vss ${nmos} ${width}
${prefix}4 n11 n12 n14 vss ${nmos} ${width}
${prefix}5 n14 n9 vss vss ${nmos} ${width}
${prefix}6 n16 n11 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n9 n9 vss vss ${nmos} ${width}
${prefix}11 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}12 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 n10 vdd vdd ${pmos} ${mir}
R14 n13 vss 10k
${prefix}15 vb1 vb1 vss vss ${nmos} ${width}
${prefix}16 n10 vb1 n13 vss ${nmos} ${width}
${prefix}17 vin1 n17 n11 vss ${nmos} ${width}
${prefix}18 n11 n18 n12 vss ${nmos} ${width}
C19 n12 vout1 1p
C20 n11 vss 1p
${prefix}21 vss n7 n17 vss ${nmos} ${width}
${prefix}22 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n7 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n7 n17 vdd ${pmos} ${mir}
${prefix}25 vss n8 n18 vss ${nmos} ${width}
${prefix}26 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n8 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n8 n18 vdd ${pmos} ${mir}
.ends blk_at_2688_clock
