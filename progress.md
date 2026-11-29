Paris Kampel, Jules Cruz, Persephone Moon

Before break, we worked on creating one character model that bounces up and 
down in the scene and getting our fundamental mechanics working. This includes
implementing some sort of timer that keeps track of our pet's status and
connecting events in the myoglwidget to animations in the shader. We started
simple by implementing just the feeding mechanic, as the logic we used to
implement this will form the basis for implementing the rest of the care
mechanics. 

The biggest hurdle we faced was figuring out how exactly to make
events in the widget trigger different animations in the shader, bridging a
connection between the two. We found that creating uniform values and setting
them in myoglwidget.cpp helped us communicate between the widget and the shader.
When an event (such as feeding) takes place, we update timers and status values
in the widget, and send a signal to the shader by changing the value of the
uniform to trigger an animation.

For example, for feeding, if the user clicks the "feed" button on the window, 
we set the uniform value of being_fed to true, and send this updated value to
the shader. The shader will check this value, and update the animations 
accordingly. 

We are finding that implementing different animations can be a little finicky,
and the sense of scale in the window feels off. It is a lot of trial and error
to place something in the right location. 

For adjusting our initial proposal, while our fundamental mechanics are
remaining the same, we are going to implement simpler animations than initially
planned.