* Adapted from Analog Circuits SKY130. analogtobi_2909, clock. See docs/blocks.md.
.subckt blk_at_2909_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n12 n11 n16 ${pmos} ${mir}
${prefix}2 n13 vss n11 n16 ${pmos} ${mir}
${prefix}3 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n15 n18 vss ${nmos} ${width}
${prefix}5 n13 n15 n17 vss ${nmos} ${width}
${prefix}6 n18 n13 vss vss ${nmos} ${width}
${prefix}7 n17 n13 vss vss ${nmos} ${width}
${prefix}8 n9 n10 vss vss ${nmos} ${width}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n10 vb1 vdd vdd ${pmos} ${mir}
R12 n14 vss 10k
${prefix}13 n10 n10 vss vss ${nmos} ${width}
${prefix}14 vb1 n10 n14 vss ${nmos} ${width}
${prefix}15 vin1 n19 n11 vss ${nmos} ${width}
${prefix}16 n11 n20 n12 vss ${nmos} ${width}
C17 n12 vout1 1p
C18 n11 vss 1p
${prefix}19 vss n7 n19 vss ${nmos} ${width}
${prefix}20 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}21 n7 vclk1 vss vss ${nmos} ${width}
${prefix}22 vdd n7 n19 vdd ${pmos} ${mir}
${prefix}23 vss n8 n20 vss ${nmos} ${width}
${prefix}24 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}25 n8 vclk2 vss vss ${nmos} ${width}
${prefix}26 vdd n8 n20 vdd ${pmos} ${mir}
.ends blk_at_2909_clock
