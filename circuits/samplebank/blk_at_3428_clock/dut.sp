* Adapted from Analog Circuits SKY130. analogtobi_3428, clock. See docs/blocks.md.
.subckt blk_at_3428_clock vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n18 n10 n13 ${pmos} ${mir}
${prefix}2 n11 vss n10 n13 ${pmos} ${mir}
${prefix}3 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n12 n15 vss ${nmos} ${width}
${prefix}5 n11 n12 n14 vss ${nmos} ${width}
${prefix}6 n15 n11 vss vss ${nmos} ${width}
${prefix}7 n14 n11 vss vss ${nmos} ${width}
${prefix}8 n8 n9 vss vss ${nmos} ${width}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
R10 vdd n9 10k
${prefix}11 n19 n9 vss vss ${nmos} ${width}
${prefix}12 n9 n9 vss vss ${nmos} ${width}
${prefix}13 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}14 n9 n19 vdd vdd ${pmos} ${mir}
${prefix}15 vin1 n20 n16 vss ${nmos} ${width}
${prefix}16 n17 n21 n18 vss ${nmos} ${width}
${prefix}17 n17 n20 vss vss ${nmos} ${width}
${prefix}18 n16 n21 vss vss ${nmos} ${width}
C19 n18 vout1 1p
C20 n17 n16 1p
${prefix}21 vss n6 n20 vss ${nmos} ${width}
${prefix}22 n6 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n6 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n6 n20 vdd ${pmos} ${mir}
${prefix}25 vss n7 n21 vss ${nmos} ${width}
${prefix}26 n7 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n7 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n7 n21 vdd ${pmos} ${mir}
.ends blk_at_3428_clock
