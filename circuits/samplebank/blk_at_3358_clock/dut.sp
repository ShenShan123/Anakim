* Adapted from Analog Circuits SKY130. analogtobi_3358, clock. See docs/blocks.md.
.subckt blk_at_3358_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n13 vss ${nmos} ${width}
${prefix}2 n12 n19 n13 vss ${nmos} ${width}
${prefix}3 n13 n10 vss vss ${nmos} ${width}
${prefix}4 n12 n14 n15 vdd ${pmos} ${mir}
${prefix}5 vout1 n14 n16 vdd ${pmos} ${mir}
${prefix}6 n16 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n10 vss vss ${nmos} ${width}
${prefix}9 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n11 vb1 vss vss ${nmos} ${width}
${prefix}11 n9 vb1 vss vss ${nmos} ${width}
${prefix}12 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 n11 vdd vdd ${pmos} ${mir}
R14 vb1 n9 10k
${prefix}15 vin1 n20 n17 vss ${nmos} ${width}
${prefix}16 n18 n21 n19 vss ${nmos} ${width}
${prefix}17 n18 n20 vss vss ${nmos} ${width}
${prefix}18 n17 n21 vss vss ${nmos} ${width}
C19 n19 vout1 1p
C20 n18 n17 1p
${prefix}21 vss n7 n20 vss ${nmos} ${width}
${prefix}22 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n7 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n7 n20 vdd ${pmos} ${mir}
${prefix}25 vss n8 n21 vss ${nmos} ${width}
${prefix}26 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n8 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n8 n21 vdd ${pmos} ${mir}
.ends blk_at_3358_clock
