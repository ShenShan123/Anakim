* Adapted from Analog Circuits SKY130. analogtobi_2763, clock. See docs/blocks.md.
.subckt blk_at_2763_clock vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}2 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}3 n17 n11 n12 n15 ${pmos} ${mir}
${prefix}4 n13 vss n12 n15 ${pmos} ${mir}
${prefix}5 n12 n8 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n17 vss vss ${nmos} ${width}
${prefix}7 n14 n13 vss vss ${nmos} ${width}
${prefix}8 n17 n17 vss vss ${nmos} ${width}
${prefix}9 n13 n13 vss vss ${nmos} ${width}
${prefix}10 n8 n9 vss vss ${nmos} ${width}
${prefix}11 n8 n8 vdd vdd ${pmos} ${mir}
R12 n9 n16 10k
R13 vdd n16 10k
R14 vdd n9 10k
${prefix}15 n16 n9 vss vss ${nmos} ${width}
${prefix}16 n9 n9 vss vss ${nmos} ${width}
${prefix}17 vin1 n18 n10 vss ${nmos} ${width}
${prefix}18 n10 n19 n11 vss ${nmos} ${width}
C19 n11 vout1 1p
C20 n10 vss 1p
${prefix}21 vss n6 n18 vss ${nmos} ${width}
${prefix}22 n6 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n6 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n6 n18 vdd ${pmos} ${mir}
${prefix}25 vss n7 n19 vss ${nmos} ${width}
${prefix}26 n7 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n7 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n7 n19 vdd ${pmos} ${mir}
.ends blk_at_2763_clock
