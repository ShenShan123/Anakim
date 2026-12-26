* Adapted from Analog Circuits SKY130. analogtobi_3148, clock. See docs/blocks.md.
.subckt blk_at_3148_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}2 n12 n15 vdd vdd ${pmos} ${mir}
${prefix}3 n17 n12 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}5 n17 n17 vss vss ${nmos} ${width}
${prefix}6 n14 vss n13 vss ${nmos} ${width}
${prefix}7 n12 n12 n13 vss ${nmos} ${width}
${prefix}8 n13 n9 vss vss ${nmos} ${width}
${prefix}9 vout1 n17 vss vss ${nmos} ${width}
${prefix}10 vb1 n9 vss vss ${nmos} ${width}
${prefix}11 n9 n9 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n9 n10 vdd vdd ${pmos} ${mir}
R14 vdd n16 10k
R15 n10 vss 10k
${prefix}16 n10 n10 n16 vdd ${pmos} ${mir}
${prefix}17 vin1 n18 n11 vss ${nmos} ${width}
${prefix}18 n11 n19 n12 vss ${nmos} ${width}
C19 n12 vout1 1p
C20 n11 vss 1p
${prefix}21 vss n7 n18 vss ${nmos} ${width}
${prefix}22 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n7 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n7 n18 vdd ${pmos} ${mir}
${prefix}25 vss n8 n19 vss ${nmos} ${width}
${prefix}26 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n8 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n8 n19 vdd ${pmos} ${mir}
.ends blk_at_3148_clock
