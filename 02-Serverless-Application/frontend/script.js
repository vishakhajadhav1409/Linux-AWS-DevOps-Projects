const API_URL = "http://127.0.0.1:3000/students";

document.getElementById("studentForm").addEventListener("submit", async function(e) {
    e.preventDefault();

    const studentData = {
        name: document.getElementById("name").value,
        email: document.getElementById("email").value
    };

    try {
        const response = await fetch(API_URL, {
            method: "POST",
            headers: {
                "Content-Type": "application/json"
            },
            body: JSON.stringify(studentData)
        });

        const result = await response.json();

        console.log(result);
        alert("Student Registered Successfully!");

    } catch (error) {
        console.error("Error:", error);
        alert("Unable to connect to server");
    }
});