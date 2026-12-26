
let x = "input string here"
var y = "something"


y = "something is going on"

func count(pr:String) {
    print(pr)
    var counter = 1;
    repeat {
        counter = counter * 2;
        print(counter)

        if (counter == 16) {
            print("got 16")
        } else if(counter == 32) {
            break
        }
    } while (counter < 128)
}

count(pr:x)

// comment
/*   more comment 


/*
 inside another!
*/
print(x)

*/
