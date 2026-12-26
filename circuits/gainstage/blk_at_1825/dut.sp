* Adapted from Analog Circuits SKY130. analogtobi_1825, core. See docs/blocks.md.
.subckt blk_at_1825 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 n11 n11 vss vss ${nmos} ${width}
${prefix}2 vout1 n11 vss vss ${nmos} ${width}
${prefix}3 n10 vin1 n9 vss ${nmos} ${width}
${prefix}4 n8 vin2 n9 vss ${nmos} ${width}
${prefix}5 n9 n6 vss vss ${nmos} ${width}
${prefix}6 n11 n8 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n6 vss vss ${nmos} ${width}
${prefix}11 n6 n6 vss vss ${nmos} ${width}
${prefix}12 n12 n7 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n6 n12 vdd vdd ${pmos} ${mir}
${prefix}15 n12 n12 vdd vdd ${pmos} ${mir}
R16 vdd n7 10k
${prefix}17 n11 n7 vss vss ${nmos} ${width}
${prefix}18 n7 n7 vss vss ${nmos} ${width}
${prefix}19 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}20 n7 n11 vdd vdd ${pmos} ${mir}
.ends blk_at_1825
