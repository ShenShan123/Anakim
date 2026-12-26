* Adapted from Analog Circuits SKY130. analogtobi_3421, clock. See docs/blocks.md.
.subckt blk_at_3421_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n19 n11 n14 ${pmos} ${mir}
${prefix}2 n12 vss n11 n14 ${pmos} ${mir}
${prefix}3 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n13 n16 vss ${nmos} ${width}
${prefix}5 n12 n13 n15 vss ${nmos} ${width}
${prefix}6 n16 n12 vss vss ${nmos} ${width}
${prefix}7 n15 n12 vss vss ${nmos} ${width}
${prefix}8 n9 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n20 n10 vss vss ${nmos} ${width}
${prefix}11 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n20 vdd vdd ${pmos} ${mir}
${prefix}13 n20 n20 vdd vdd ${pmos} ${mir}
R14 vdd n10 10k
${prefix}15 n10 n10 vss vss ${nmos} ${width}
${prefix}16 vin1 n21 n17 vss ${nmos} ${width}
${prefix}17 n18 n22 n19 vss ${nmos} ${width}
${prefix}18 n18 n21 vss vss ${nmos} ${width}
${prefix}19 n17 n22 vss vss ${nmos} ${width}
C20 n19 vout1 1p
C21 n18 n17 1p
${prefix}22 vss n7 n21 vss ${nmos} ${width}
${prefix}23 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}24 n7 vclk1 vss vss ${nmos} ${width}
${prefix}25 vdd n7 n21 vdd ${pmos} ${mir}
${prefix}26 vss n8 n22 vss ${nmos} ${width}
${prefix}27 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}28 n8 vclk2 vss vss ${nmos} ${width}
${prefix}29 vdd n8 n22 vdd ${pmos} ${mir}
.ends blk_at_3421_clock
