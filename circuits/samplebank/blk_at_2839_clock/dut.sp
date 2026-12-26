* Adapted from Analog Circuits SKY130. analogtobi_2839, clock. See docs/blocks.md.
.subckt blk_at_2839_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n14 vss ${nmos} ${width}
${prefix}2 n12 n13 n14 vss ${nmos} ${width}
${prefix}3 n14 n10 vss vss ${nmos} ${width}
${prefix}4 n12 n16 n17 vdd ${pmos} ${mir}
${prefix}5 vout1 n16 n18 vdd ${pmos} ${mir}
${prefix}6 n18 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n17 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n10 vss vss ${nmos} ${width}
${prefix}9 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n9 n9 vss vss ${nmos} ${width}
${prefix}11 n15 n9 vss vss ${nmos} ${width}
${prefix}12 n11 vb1 n15 vss ${nmos} ${width}
${prefix}13 vb1 vb1 vss vss ${nmos} ${width}
${prefix}14 n9 n11 vdd vdd ${pmos} ${mir}
${prefix}15 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}16 vb1 n11 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 n19 n12 vss ${nmos} ${width}
${prefix}18 n12 n20 n13 vss ${nmos} ${width}
C19 n13 vout1 1p
C20 n12 vss 1p
${prefix}21 vss n7 n19 vss ${nmos} ${width}
${prefix}22 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n7 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n7 n19 vdd ${pmos} ${mir}
${prefix}25 vss n8 n20 vss ${nmos} ${width}
${prefix}26 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n8 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n8 n20 vdd ${pmos} ${mir}
.ends blk_at_2839_clock
