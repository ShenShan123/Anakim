* Adapted from Analog Circuits SKY130. analogtobi_2841, clock. See docs/blocks.md.
.subckt blk_at_2841_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n13 vss ${nmos} ${width}
${prefix}2 n11 n12 n13 vss ${nmos} ${width}
${prefix}3 n13 n9 vss vss ${nmos} ${width}
${prefix}4 n11 n14 n15 vdd ${pmos} ${mir}
${prefix}5 vout1 n14 n16 vdd ${pmos} ${mir}
${prefix}6 n16 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n15 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n9 n9 vss vss ${nmos} ${width}
${prefix}9 vb1 n10 vss vss ${nmos} ${width}
${prefix}10 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 vb1 vb1 vdd vdd ${pmos} ${mir}
R12 vdd n10 10k
${prefix}13 n17 n10 vss vss ${nmos} ${width}
${prefix}14 n10 n10 vss vss ${nmos} ${width}
${prefix}15 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}16 n10 n17 vdd vdd ${pmos} ${mir}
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
.ends blk_at_2841_clock
