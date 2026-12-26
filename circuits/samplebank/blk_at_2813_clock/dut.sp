* Adapted from Analog Circuits SKY130. analogtobi_2813, clock. See docs/blocks.md.
.subckt blk_at_2813_clock vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n14 vss ${nmos} ${width}
${prefix}2 n9 n13 n14 vss ${nmos} ${width}
${prefix}3 n14 n10 vss vss ${nmos} ${width}
${prefix}4 vout1 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n9 n10 vss vss ${nmos} ${width}
${prefix}7 n10 n10 vss vss ${nmos} ${width}
${prefix}8 n15 n11 vss vss ${nmos} ${width}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n10 n15 vdd vdd ${pmos} ${mir}
${prefix}11 n15 n15 vdd vdd ${pmos} ${mir}
R12 n8 vss 10k
R13 vdd n11 10k
${prefix}14 n11 n11 n8 vss ${nmos} ${width}
${prefix}15 vin1 n16 n12 vss ${nmos} ${width}
${prefix}16 n12 n17 n13 vss ${nmos} ${width}
C17 n13 vout1 1p
C18 n12 vss 1p
${prefix}19 vss n6 n16 vss ${nmos} ${width}
${prefix}20 n6 vclk1 vdd vdd ${pmos} ${mir}
${prefix}21 n6 vclk1 vss vss ${nmos} ${width}
${prefix}22 vdd n6 n16 vdd ${pmos} ${mir}
${prefix}23 vss n7 n17 vss ${nmos} ${width}
${prefix}24 n7 vclk2 vdd vdd ${pmos} ${mir}
${prefix}25 n7 vclk2 vss vss ${nmos} ${width}
${prefix}26 vdd n7 n17 vdd ${pmos} ${mir}
.ends blk_at_2813_clock
