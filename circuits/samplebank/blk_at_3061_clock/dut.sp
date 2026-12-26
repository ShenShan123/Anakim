* Adapted from Analog Circuits SKY130. analogtobi_3061, clock. See docs/blocks.md.
.subckt blk_at_3061_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n17 vss vss ${nmos} ${width}
${prefix}2 n17 n17 vss vss ${nmos} ${width}
${prefix}3 vout1 n17 n13 n18 ${pmos} ${mir}
${prefix}4 n17 vss n13 n18 ${pmos} ${mir}
${prefix}5 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}6 n14 n15 vss vss ${nmos} ${width}
${prefix}7 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n11 n15 vss ${nmos} ${width}
${prefix}9 n12 n9 n10 vss ${nmos} ${width}
${prefix}10 n11 n11 n10 vss ${nmos} ${width}
${prefix}11 n9 n9 n12 vss ${nmos} ${width}
${prefix}12 n15 n15 vss vss ${nmos} ${width}
${prefix}13 vb1 n12 vss vss ${nmos} ${width}
${prefix}14 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}16 n15 vb1 vdd vdd ${pmos} ${mir}
${prefix}17 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}18 vin1 n19 n16 vss ${nmos} ${width}
${prefix}19 n16 n20 n17 vss ${nmos} ${width}
C20 n17 vout1 1p
C21 n16 vss 1p
${prefix}22 vss n7 n19 vss ${nmos} ${width}
${prefix}23 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}24 n7 vclk1 vss vss ${nmos} ${width}
${prefix}25 vdd n7 n19 vdd ${pmos} ${mir}
${prefix}26 vss n8 n20 vss ${nmos} ${width}
${prefix}27 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}28 n8 vclk2 vss vss ${nmos} ${width}
${prefix}29 vdd n8 n20 vdd ${pmos} ${mir}
.ends blk_at_3061_clock
