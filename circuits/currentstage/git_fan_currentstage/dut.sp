* AnalogGym Fan SMC with a source-degenerated current output
* Adapted from pinned Git sources. See docs/git-circuits.md.
.subckt git_fan_currentstage vin out bias vdd vss
${prefix}1 drive n5 vdd vdd ${pmos} ${mir}
${prefix}2 n6 n7 vdd vdd ${pmos} ${mir}
${prefix}3 n8 n5 vdd vdd ${pmos} ${mir}
${prefix}4 n5 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n10 vin n11 n11 ${pmos} ${mir}
${prefix}7 n12 sense n11 n11 ${pmos} ${mir}
${prefix}8 n11 n7 vdd vdd ${pmos} ${mir}
${prefix}9 n13 n7 vdd vdd ${pmos} ${mir}
${prefix}10 n14 n7 vdd vdd ${pmos} ${mir}
${prefix}11 n15 n7 vdd vdd ${pmos} ${mir}
${prefix}12 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}13 drive n6 vss vss ${nmos} ${width}
${prefix}14 n6 n8 vss vss ${nmos} ${width}
${prefix}15 n8 n8 vss vss ${nmos} ${width}
${prefix}16 n12 n15 vss vss ${nmos} ${width}
${prefix}17 n9 n13 n12 vss ${nmos} ${width}
${prefix}18 n10 n15 vss vss ${nmos} ${width}
${prefix}19 n5 n13 n10 vss ${nmos} ${width}
${prefix}20 n16 n15 vss vss ${nmos} ${width}
${prefix}21 n13 n13 vss vss ${nmos} ${width}
${prefix}22 n15 n13 n16 vss ${nmos} ${width}
${prefix}23 n17 n15 vss vss ${nmos} ${width}
${prefix}24 n14 n13 n17 vss ${nmos} ${width}
G25 n7 vss cur='v(bias,vss)*10u/vd'
C26 n5 drive '1*1p'
${prefix}load vdd drive sense vss ${nmos} ${width}
Rset sense out 5k
.ends git_fan_currentstage
