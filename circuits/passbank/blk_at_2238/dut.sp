* Adapted from Analog Circuits SKY130. analogtobi_2238, core. See docs/blocks.md.
.subckt blk_at_2238 vdd vin1 vout1 vref1 vss
${prefix}1 n13 n13 vss vss ${nmos} ${width}
${prefix}2 n5 n13 vss vss ${nmos} ${width}
${prefix}3 n10 vref1 n9 vss ${nmos} ${width}
${prefix}4 n8 n12 n9 vss ${nmos} ${width}
${prefix}5 n9 n6 vss vss ${nmos} ${width}
${prefix}6 n13 n8 vdd vdd ${pmos} ${mir}
${prefix}7 n5 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}10 n6 n6 vss vss ${nmos} ${width}
${prefix}11 n6 n7 vdd vdd ${pmos} ${mir}
R12 vdd n11 10k
R13 n7 vss 10k
${prefix}14 n7 n7 n11 vdd ${pmos} ${mir}
${prefix}15 vin1 n5 vout1 vout1 ${nmos} ${width}
R16 n8 vss 10k
R17 n12 vss 10k
R18 vout1 n12 10k
C19 vout1 n8 1p
.ends blk_at_2238
